#!/bin/bash
# Smoke test of a built image: ./test.sh <image>
set -e

image=${1:?usage: ./test.sh <image>}

# The default command must keep the container running: it is how SSH is served
c=$(docker run -d "$image")
trap 'docker rm -f "$c" >/dev/null' EXIT
# 30 seconds: a broken image can take more than 6 to exit
if timeout 30 docker wait "$c" >/dev/null; then
  echo "FAIL: the default command exited"
  docker logs "$c"
  exit 1
fi
echo "OK: the default command keeps running"

docker exec "$c" ssh-keyscan -T 10 127.0.0.1 2>/dev/null | grep -q ssh- || { echo "FAIL: no SSH server"; exit 1; }
echo "OK: SSH answers"

# Compile, assemble and link the way a Saturn project does: works without any library
docker exec "$c" bash -ec '
  cd "$(mktemp -d)"
  echo "int zero[4]; int main(void) { return zero[0]; }" > main.c
  "$CC" -m2 -nostdlib -T"$SATURN_COMMON/Saturn.lnk" "$SATURN_COMMON/crt0.s" main.c -o main.elf -lgcc
  echo "OK: a program links"'

# Boot crt0.s in Mednafen: .bss is filled with garbage first, crt0 must clear it and nothing past it, then run
# the C++ constructors. -fdata-sections: Saturn.lnk must also place .bss.*. User 1234: the BIOS must be readable by all.
# The program writes the result to the backup RAM, which Mednafen saves to a file
docker exec -i -u 1234 "$c" bash -es <<'EOF'
cd "$(mktemp -d)"
cat > main.cpp <<'C'
extern volatile unsigned char _bss_start[], _bss_end[];
extern void start(void) __asm__("ssStart");
unsigned char big[70001];
static volatile int seven = 7;
struct Global { int v; Global() { v = seven; } };
static volatile Global global;
__attribute__((section("SLSTART"), used)) void poison(void) {
  volatile unsigned char *p;
  for (p = _bss_start; p < _bss_end; p++) *p = 0xA5;
  *_bss_end = 0xC3;
  start();
}
int main(void) {
  volatile unsigned char *p, *backup = (unsigned char *)0x20180001;
  const char *s = "CRT0 PASS";
  if (global.v != 7) s = "CRT0 FAIL";
  global.v = 0; // the only byte of .bss that a constructor changed
  __asm__ volatile("" : : "r"(big));
  for (p = _bss_start; p < _bss_end; p++) if (*p) s = "CRT0 FAIL";
  if (*_bss_end != 0xC3) s = "CRT0 FAIL";
  for (; *s; s++, backup += 2) *backup = *s;
  for (;;);
}
C
"$CXX" -m2 -O1 -ffreestanding -fno-exceptions -fdata-sections -nostdlib -T"$SATURN_COMMON/Saturn.lnk" "$SATURN_COMMON/crt0.s" main.cpp -o main.elf -lgcc
mkdir -p CD mednafen
"$OBJCOPY" -O binary main.elf CD/0.bin
echo "$PWD/CD/0.bin" > CD/FILES.txt
{ "$SATURN_IPMAKER/IPMaker" -v -o CD/IP.BIN -t TEST \
  && "$SATURN_CD/create_cd.sh" TEST SBL SBL IP.BIN test.iso "$PWD/"; } > cd.log 2>&1 || { cat cd.log; exit 1; }
printf 'FILE "test.iso" BINARY\n  TRACK 01 MODE1/2048\n    INDEX 01 00:00:00\n' > test.cue
ln -s "$SATURN_MEDNAFEN/firmware" mednafen/firmware
MEDNAFEN_HOME=$PWD/mednafen mednafen -sound 0 -video.driver softfb test.cue > emu.log 2>&1 &
result=
for ((i = 0; i < 90; i++)); do # about 15 seconds on a desktop
  result=$(grep -aohr "CRT0 PASS\|CRT0 FAIL" mednafen/sav 2>/dev/null) && break
  kill -0 $! 2>/dev/null || break # Mednafen stopped
  sleep 1
done
kill $! 2>/dev/null || true
[ "$result" = "CRT0 PASS" ] || { tail emu.log; echo "FAIL: crt0.s boot test: ${result:-no result}"; exit 1; }
echo "OK: crt0.s boots, clears .bss and runs the C++ constructors"
EOF

# Each sample .cue needs its disc image; biplane and VDP2 - ColorCalc are not built (broken upstream)
# The INSTALL_* variables say which samples the image was built with
docker exec "$c" bash -c '
  failed=0
  check() { # <name> <folder> <expected: 1 or 0> [<files, when there is no .cue>]
    [ "$3" = 1 ] || { echo "SKIP: $1 not installed"; return; }
    count=0
    while IFS= read -r cue; do
      count=$((count + 1))
      [ -z "$4" ] || continue
      iso=$(sed -n "s/^FILE \"\(.*\)\".*/\1/p" "$cue" | head -1)
      [ -s "$(dirname "$cue")/$iso" ] || { echo "FAIL: $cue has no $iso"; failed=1; }
    done < <(find "$2" -name "${4:-*.cue}" -not -path "*/src/*" -not -name biplane.cue)
    [ $count -gt 0 ] || { echo "FAIL: no $1 in $2"; failed=1; }
    echo "$1: $count"
  }
  sbl=${INSTALL_SBL_LIB:-1}
  check "SGL samples" "$SATURN_SGL" $((${INSTALL_SGL_LIB:-1} & sbl & ${INSTALL_SGL_SAMPLES:-1}))
  check "SBL samples" "$SATURN_SBL/segasmp" $((sbl & ${INSTALL_SBL_SAMPLES:-1}))
  check "SBL examples" "$SATURN_SBL/examples" $((sbl & ${INSTALL_SBL_EXAMPLES:-1}))
  check "SBL 6.3 samples" "$SATURN_SBL63/segasmp" $((${INSTALL_SBL63_LIB:-1} & ${INSTALL_SBL63_SAMPLES:-1})) "*.elf"
  check "SaturnSDK samples" "$SATURN_SAMPLES" ${INSTALL_SATURNSDK_SAMPLES:-1} "*.elf"
  check "Jo Engine samples" "$SATURN_JOENGINE/Samples" $((${INSTALL_JO_ENGINE_LIB:-1} & ${INSTALL_JO_ENGINE_SAMPLES:-1}))
  check "Yaul examples" "$SATURN_YAUL/examples" $((${INSTALL_YAUL_LIB:-1} & ${INSTALL_YAUL_SAMPLES:-1}))
  check "SRL samples" "$SATURN_SRL/Samples" ${INSTALL_SRL_LIB:-1}
  # A Yaul project needs the YAUL_* variables
  if [ "${INSTALL_YAUL_LIB:-1}" = 1 ] && [ "${INSTALL_YAUL_SAMPLES:-1}" = 1 ]; then
    make -n -C "$SATURN_YAUL/examples/vdp1-balls" >/dev/null || { echo "FAIL: make in a Yaul example"; failed=1; }
  fi
  [ $failed -eq 0 ] && echo "OK: the expected sample disc images exist"'

# sgl.h includes sl_def.h: it must compile whether SBL is installed or not
docker exec "$c" bash -c '
  if [ ! -f "$SATURN_SGL/include/sgl.h" ]; then echo "SKIP: SGL not installed"; exit 0; fi
  echo "#include <sgl.h>" | "$CC" -std=gnu11 -DMODEL_S -D_SH -fsyntax-only \
    -I"$SATURN_SGL/include" -I"$SATURN_SBL/segalib/include" -x c - \
    && echo "OK: sgl.h compiles"'
