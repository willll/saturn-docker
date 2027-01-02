# saturn-docker

A ready-to-use development environment for the **SEGA Saturn**: an SH-2 GCC cross toolchain with the main Saturn libraries, samples and tools installed and configured.

Source, Dockerfile and full documentation: **https://github.com/willll/saturn-docker**

## Quick start

There is no `latest` tag. Pick a GCC version from the table below.

```bash
docker pull willll/saturn-docker:gcc_14.4.0

# Interactive shell, with the current folder mounted as /saturn
docker run -it --rm -v "$(pwd)":/saturn willll/saturn-docker:gcc_14.4.0 /bin/bash
```

Inside the container, the SH-2 compiler is already on `PATH` and `CC`, `CXX`, `AS`, `LD`, `AR`, `OBJCOPY` point at it:

```bash
sh-elf-gcc --version
```

## Tags

Each tag is built with a different GCC version for the SH-2 (`sh-elf`), from the matching `gcc_<version>` branch of [Saturn-SDK-GCC-SH2](https://github.com/willll/Saturn-SDK-GCC-SH2). Apart from the differences noted below, the tags share the same contents.

The 2024 tags (12.2.0, 12.3.0 and 13.2.0) are older images, and their toolchain branches now end in `_deprecated` (for example `gcc_12.3.0_deprecated`). They have Jo Engine 2024.2, no SBL 6.3 and no SRL, do not have Mednafen, FTX or the SCU-DSP assembler on `PATH`, and start in `/opt/saturn/tmp/` instead of `/saturn`.

| Tag | GCC (SH-2) | Notes |
|-----|-----------|-------|
| `gcc_16.2.0` | 16.2.0 | |
| `gcc_16.1.0` | 16.1.0 | Deprecated: use `gcc_16.2.0` |
| `gcc_15.3.0` | 15.3.0 | |
| `gcc_15.2.0` | 15.2.0 | |
| `gcc_15.1.0` | 15.1.0 | Deprecated: use `gcc_15.3.0` |
| `gcc_14.4.0` | 14.4.0 | Default version of the Dockerfile |
| `gcc_14.3.0` | 14.3.0 | |
| `gcc_14.2.0` | 14.2.0 | |
| `gcc_14.2.0_vanilla` | 14.2.0 | Compiler and tools only: no SGL, SBL, Jo Engine, Yaul, SRL or samples |
| `gcc_13.3.0` | 13.3.0 | SRL without 5 samples that GCC 13 cannot build: `Sound - CDDA`, `STL`, `VDP1 - 2D Sprite sphere`, `VDP1 - 3D - Flat teapot`, `VDP1 - 3D - Smooth teapot` |
| `gcc_13.2.0` | 13.2.0 | Deprecated, no longer updated (last built 2024-07) |
| `gcc_12.3.0` | 12.3.0 | Deprecated, no longer updated (last built 2024-07) |
| `gcc_12.2.0` | 12.2.0 | Deprecated, no longer updated (last built 2024-07) |
| `gcc_10.4.0` | 10.4.0 | No SRL (needs GCC 13+) |
| `gcc_9.5.0`  | 9.5.0  | No SRL (needs GCC 13+) |
| `gcc_8.4.0`  | 8.4.0  | No SRL (needs GCC 13+) |

Deprecated tags stay available but get no fixes; prefer a current tag for new work.

## What's inside

This section describes the current images, not the 2024 tags (12.2.0, 12.3.0 and 13.2.0).

Everything lives under `/opt/saturn`. The working directory is `/saturn` (a volume).

**Toolchain**
- SH-2 GCC cross compiler (`sh-elf-*`), binutils and newlib
- CMake modules and a common linker script / `crt0.s` for Saturn projects

**Libraries, each built with its samples**
- SGL 3.02 and SBL 6.01 (SEGA's official libraries)
- SBL 6.3 (SBL 6.2 rebuilt for a modern sh-elf GCC, with SGL 3.20)
- SaturnSDK samples
- [Jo Engine](https://www.jo-engine.org/) 2026.5
- [Yaul](https://github.com/yaul-org/libyaul) 0.3.1, with its examples
- [SRL — SaturnRingLib](https://github.com/ReyeMe/SaturnRingLib) 0.9.2 (C++23, GCC 13+ tags only)

**Tools**
- CD image tools: mkisofs / xorriso, IPMaker (IP.BIN), CueMaker
- Mednafen (Saturn emulator, headless mode supported)
- FTX, satconv, SCU-DSP assembler
- Boost, CMake, Ninja, clang-format, clang-tidy, cppcheck, gdb-multiarch

## Common usage

**Use a USB / serial device** (e.g. a USB dev cart):

```bash
docker run -it --rm --device=/dev/ttyUSB0:/dev/ttyUSB0 \
  -v "$(pwd)":/saturn willll/saturn-docker:gcc_14.4.0 /bin/bash
```

**Remote development over SSH** (e.g. VS Code Remote-SSH). The SSH server starts only when the container runs as root:

```bash
docker run -d -p 127.0.0.1:2222:22 --user root -v "$(pwd)":/saturn willll/saturn-docker:gcc_14.4.0 sleep infinity
ssh -p 2222 root@localhost
```

Each new container makes its own SSH host key. If `ssh` says the host key changed, forget the old one: `ssh-keygen -R '[localhost]:2222'`.

> ⚠️ The image is meant for local development: root's password is `root` and SSH allows password login. Keep `127.0.0.1:` in `-p`, so that only your computer can reach the SSH port: plain `-p 2222:22` opens it on every network interface.

## Build your own

Clone the repository and pick the GCC version and components with build arguments:

```bash
git clone https://github.com/willll/saturn-docker.git
cd saturn-docker
docker build --build-arg GCC_VERSION_ARG=14.4.0 -t saturn-docker .
```

SRL needs GCC 13 or newer. For an older GCC, switch it off (`build.sh` does this for you):

```bash
docker build --build-arg GCC_VERSION_ARG=10.4.0 --build-arg INSTALL_SRL_LIB=0 -t saturn-docker .
```

Every library and sample set can be switched off (`INSTALL_SGL_LIB=0`, `INSTALL_YAUL_SAMPLES=0`, …). The full list of build arguments is in the [README](https://github.com/willll/saturn-docker#list-of-variables).

## Links

- Source and issues: https://github.com/willll/saturn-docker
- SH-2 toolchain scripts: https://github.com/willll/Saturn-SDK-GCC-SH2
- VS Code setup: https://github.com/willll/saturn-docker/blob/main/Documentation/VisualIdiot.md

## License

The [license](https://github.com/willll/saturn-docker/blob/main/LICENSE) covers only the original work of this project. SEGA's files (SGL, SBL, their samples and the Saturn BIOS) and the third-party software in the images stay under the copyright and the license of their owners. This project is not affiliated with or endorsed by SEGA.
