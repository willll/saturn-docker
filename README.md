## Table of Contents
1. [Goal](#goal)
2. [Usage](#usage)
   - [Build it](#build-it)
   - [Run it](#run-it)
   - [Map a device from host to container](#map-a-device-from-host-to-container)
   - [Use it in an IDE](#use-it-in-an-ide)
   - [Change GCC Version for SH2](#change-gcc-version-for-sh2)
     - [Available GCC Versions](#available-gcc-versions)
     - [Example](#example)
     - [Advanced Build Examples](#advanced-build-examples)
   - [Docker Hub](#docker-hub)
   - [Mount with SSHFS](#mount-with-sshfs)
   - [Copy Your SSH Key into the Container](#copy-your-ssh-key-into-the-container)
3. [Content](#content)
   - [List of variables](#list-of-variables)
     - [System & Build variables](#system--build-variables)
     - [SSHD variables](#sshd-variables)
     - [Boost variables](#boost-variables)
     - [FTX variables](#ftx-variables)
     - [Mednafen variables](#mednafen-variables)
     - [GCC(SH2) build variables](#gccsh2-build-variables)
     - [GCC(M68K) build variables](#gccm68k-build-variables)
     - [SGL variables](#sgl-variables)
     - [SBL variables](#sbl-variables)
     - [SBL 6.3 variables](#sbl-63-variables)
     - [SATURN SDK variables](#saturn-sdk-variables)
     - [JO ENGINE variables](#jo-engine-variables)
     - [Yaul variables](#yaul-variables)
     - [SRL variables](#srl-variables)
     - [CyberwarriorX CDC](#cyberwarriorx-cdc)
   - [Tools](#tools)
     - [SGL 3.02](#sgl-302)
     - [SBL 6.01](#sbl-601)
     - [SBL 6.3](#sbl-63)
     - [SDK Samples](#sdk-samples)
     - [Jo Engine 2026.5](#jo-engine-20265)
     - [Yaul Version 0.3.1](#yaul-version-031)
     - [SRL Version 0.9.2](#srl-version-092)
4. [Misc Notes](#misc-notes)
5. [License](#license)

---

## Goal

Provide a cross-platform starting point with everything set up and ready to use out of the box.

---

## Usage

### Build it
To build the Docker image:
```bash
docker build -t saturn-docker . --file ./Dockerfile
```

To check a built image (the container stays up, SSH answers, a program links, `crt0.s` boots in Mednafen, the samples of each library exist, `sgl.h` compiles):
```bash
./test.sh saturn-docker
```
`build.sh` and `build_vanilla.sh` run it before pushing.

### Run it
To run the container interactively:
```bash
docker run -it --rm -v $(pwd):/saturn saturn-docker /bin/bash
```
To run the container with SSH support (the SSH server starts only when the container runs as root, which is the default):
```bash
docker run -it -p 127.0.0.1:2222:22 --rm -v $(pwd):/saturn saturn-docker /bin/bash
```
Keep `127.0.0.1:`: root's password is `root`, and plain `-p 2222:22` opens SSH on every network interface.

Each new container makes its own SSH host key. If `ssh` then says the host key changed, forget the old one: `ssh-keygen -R '[127.0.0.1]:2222'`.

To run the container as the current user (without SSH):
```bash
docker run -it --rm --user $(id -u):$(id -g) -v $(pwd):/saturn saturn-docker /bin/bash
```

### Map a device from host to container
To map a device from the host to the container, you can use the `--device` flag with `docker run`. For example, to map `/dev/ttyUSB0` on the host to `/dev/ttyUSB0` in the container:
```bash
docker run -it --rm --device=/dev/ttyUSB0:/dev/ttyUSB0 -v $(pwd):/saturn saturn-docker /bin/bash
```
Alternatively, add the device to the `build-saturn` service in `compose.yaml`, and keep its other lines:
```yaml
    devices:
      - "/dev/ttyUSB0:/dev/ttyUSB0"
```

For dynamic device access (when device paths change), you can allow a class of devices with `--device-cgroup-rule`. For example, allow all USB serial (`ttyUSB*`) devices (major 188), and give access rights to /dev/bus/usb (major 189):
```bash
docker run -it --rm \
  --device-cgroup-rule='c 188:* rmw' \
  --device-cgroup-rule='c 189:* rmw' \
  -v /dev/bus/usb:/dev/bus/usb \
  -v /dev:/dev \
  -v $(pwd):/saturn saturn-docker /bin/bash
```
You still need the device node to exist in the container. If it does not appear automatically, add a bind mount for a specific device or run the container in privileged mode.

### Use it in an IDE
For IDE integration, refer to:
- [VSCode Setup](Documentation/VisualIdiot.md)

### Change GCC Version for SH2
The default GCC version is **14.4.0**. To change it, use the `--build-arg GCC_VERSION_ARG` parameter during the build process.

#### Available GCC Versions
- **16.2.0**
- ~~**16.1.0**~~ (deprecated)
- **15.3.0**
- **15.2.0**
- ~~**15.1.0**~~ (deprecated)
- **14.4.0** (default)
- **14.3.0**
- **14.2.0** 
- ~~**14.1.0**~~ (deprecated: use `GCC_VERSION_ARG=14.1.0_deprecated`)
- **13.3.0**
- ~~**13.2.0**~~ (deprecated: use `GCC_VERSION_ARG=13.2.0_deprecated`)
- **12.4.0**
- ~~**12.3.0**~~ (deprecated: use `GCC_VERSION_ARG=12.3.0_deprecated`)
- ~~**12.2.0**~~ (deprecated: use `GCC_VERSION_ARG=12.2.0_deprecated`)
- **11.5.0**
- ~~**11.3.0**~~ (deprecated: use `GCC_VERSION_ARG=11.3.0_deprecated`)
- **10.4.0**
- **9.5.0**
- **8.4.0**
- **4.9.4**
- **2.95.3** (the Saturn-era GCC: C and C++, no C++ standard library)

SRL needs GCC 13 or newer: for an older version, add `--build-arg INSTALL_SRL_LIB=0` (`build.sh` does it for you).

#### Example
```bash
docker build --build-arg GCC_VERSION_ARG=14.4.0 -t saturn-docker . --file ./Dockerfile
```

#### Advanced Build Examples
```bash
docker build \
  --build-arg GCC_VERSION_ARG=14.4.0 \
  --build-arg INSTALL_SATURNSDK_SAMPLES=0 \
  --build-arg INSTALL_JO_ENGINE_LIB=0 \
  --build-arg INSTALL_JO_ENGINE_SAMPLES=0 \
  --build-arg INSTALL_YAUL_LIB_ARG=0 \
  --build-arg INSTALL_YAUL_SAMPLES=0 \
  --build-arg INSTALL_SBL_LIB=1 \
  --build-arg INSTALL_SBL_SAMPLES=0 \
  --build-arg INSTALL_SBL_EXAMPLES=0 \
  --build-arg INSTALL_SGL_LIB=0 \
  --build-arg INSTALL_SGL_SAMPLES=0 \
  --build-arg INSTALL_SBL63_LIB=0 \
  --build-arg INSTALL_SBL63_SAMPLES=0 \
  --build-arg INSTALL_SRL_LIB=0 \
  -t saturn-docker . --file ./Dockerfile
```

```bash
docker build  --build-arg GCC_VERSION_ARG=12.4.0 \
  --build-arg INSTALL_SRL_LIB=0 \
  --build-arg INSTALL_SATURNSDK_SAMPLES=1 \
  --build-arg INSTALL_JO_ENGINE_LIB=1 \
  --build-arg INSTALL_JO_ENGINE_SAMPLES=1 \
  --build-arg INSTALL_YAUL_LIB_ARG=1 \
  --build-arg INSTALL_YAUL_SAMPLES=1 \
  --build-arg INSTALL_SBL_LIB=1 \
  --build-arg INSTALL_SBL_SAMPLES=1 \
  --build-arg INSTALL_SBL_EXAMPLES=1 \
  --build-arg INSTALL_SGL_LIB=1 \
  --build-arg INSTALL_SGL_SAMPLES=1 \
  --build-arg MAKEFLAGS_ARG="-j 8" \
  -t saturn-docker . --file ./Dockerfile
```

### Docker Hub
Explore the images on Docker Hub: [Saturn Docker Tags](https://hub.docker.com/r/willll/saturn-docker/tags).

### Mount with SSHFS
To mount the container with SSHFS:
```bash
mkdir -p ~/saturn-sshfs
sudo sshfs -o allow_other root@127.0.0.1:/saturn ~/saturn-sshfs/ -p 2222
```
`sudo` makes `sshfs` use root's list of known hosts: if the host key changed, forget the old one with `sudo ssh-keygen -R '[127.0.0.1]:2222'`.

If the container runs on a remote server (here `192.168.1.161`), its SSH port is only open on that server. Forward it first, and leave this running while you use the mount:
```bash
ssh -N -L 2222:127.0.0.1:2222 root@192.168.1.161
```

### Copy Your SSH Key into the Container
```bash
docker build --build-arg ssh_pub_key="$(cat ~/.ssh/id_ed25519.pub)" -t saturn-docker . --file ./Dockerfile
```

---

## Content

### List of variables

#### System & Build variables

| Variable          | Default Value | Description                         |
|-------------------|---------------|-------------------------------------|
| `UNAME`           | ubuntu        | User name inside the container      |
| `UID`             | 1000          | User ID                             |
| `GID`             | 1000          | Group ID                            |
| `CREATEINSTALLER` | "NO"          | Create an installer                 |

#### SSHD variables

| Variable        | Default Value | Description          |
|------------------|---------------|----------------------|
| `ssh_pub_key`    | *(empty)*     | SSH public key content |

#### Boost variables

| Variable        | Default Value | Description          |
|------------------|---------------|----------------------|
| `INSTALL_BOOST_LIB`    | 1     | 0 to disable Boost installation (CueMaker and ftx need it: keep 1 unless you remove them) |

#### FTX variables

| Variable           | Default Value | Description                         |
|---------------------|---------------|-------------------------------------|
| `FTX_TAG`           | v1.2          | Specify the version/tag             |

#### Mednafen variables

| Variable           | Default Value | Description                         |
|---------------------|---------------|-------------------------------------|
| `MEDNAFEN_TAG`      | v.02          | Specify the version/tag             |
| `MEDNAFEN_SHA256`   | *(sha256 of v.02)* | SHA-256 of that tag's `mednafen` binary: change it with `MEDNAFEN_TAG` |

#### GCC(SH2) build variables

| Variable           | Default Value | Description                         |
|---------------------|---------------|-------------------------------------|
| `MAKEFLAGS_ARG`     | "-j 1"        | Extra parameters for `make`: `"-j 8"` builds GCC and the libraries with 8 jobs |
| `GCC_VERSION_ARG`   | 14.4.0        | GCC version                        |
| `NCPU`              | 1             | Number of jobs to build automake only: for GCC, use `MAKEFLAGS_ARG` |
| `BUILD_TYPE_ARG`    | Release       | Build type (Release/Debug)          |

#### GCC(M68K) build variables

| Variable           | Default Value | Description                         |
|---------------------|---------------|-------------------------------------|
| `INSTALL_M68K_GCC`  | 0             | 1 to install M68K GCC compiler      |

#### SGL variables

| Variable             | Default Value | Description             |
|-----------------------|---------------|-------------------------|
| `INSTALL_SGL_LIB`     | 1             | 0 to disable SGL library |
| `INSTALL_SGL_SAMPLES` | 1             | 0 to disable SGL samples (needs `INSTALL_SGL_LIB=1` and `INSTALL_SBL_LIB=1`) |

#### SBL variables

These install SBL **6.01** in `$SATURN_SBL` (`/opt/saturn/sbl`).

| Variable               | Default Value | Description       |
|-------------------------|---------------|-------------------|
| `INSTALL_SBL_LIB`      | 1             | 0 to disable      |
| `INSTALL_SBL_SAMPLES`  | 1             | 0 to disable (needs `INSTALL_SBL_LIB=1`) |
| `INSTALL_SBL_EXAMPLES` | 1             | 0 to disable (needs `INSTALL_SBL_LIB=1`) |

#### SBL 6.3 variables

These install SBL **6.3** in `$SATURN_SBL63` (`/opt/saturn/sbl63`), next to SBL 6.01.

| Variable                | Default Value | Description       |
|--------------------------|---------------|-------------------|
| `INSTALL_SBL63_LIB`     | 1             | 0 to disable      |
| `INSTALL_SBL63_SAMPLES` | 1             | 0 to disable (needs `INSTALL_SBL63_LIB=1`) |

#### SATURN SDK variables

| Variable                     | Default Value | Description       |
|-------------------------------|---------------|-------------------|
| `INSTALL_SATURNSDK_SAMPLES`  | 1             | 0 to disable      |

#### JO ENGINE variables

| Variable                 | Default Value | Description       |
|---------------------------|---------------|-------------------|
| `INSTALL_JO_ENGINE_LIB`   | 1             | 0 to disable      |
| `INSTALL_JO_ENGINE_SAMPLES` | 1           | 0 to disable      |
| `JO_ENGINE_TAG`           | v2026.5       | Specify the version/tag |

#### Yaul variables

| Variable                     | Default Value                     | Description                                |
|-------------------------------|-----------------------------------|--------------------------------------------|
| `INSTALL_YAUL_LIB_ARG`        | 1                                 | 0 to disable                               |
| `INSTALL_YAUL_SAMPLES`        | 1                                 | 0 to disable                               |
| `YAUL_TAG`                    | 0.3.1                             | Tag to retrieve from Yaul's GitHub         |
| `YAUL_EXAMPLES_COMMIT_SHA`    | 66b648eb059bb8bb7392eac70821605a68205b85 | Commit to build from Yaul examples GitHub (latest `develop`, 2025-03-06) |

#### SRL variables

| Variable                 | Default Value | Description       |
|---------------------------|---------------|-------------------|
| `INSTALL_SRL_LIB`   | 1             | 0 to disable (SRL needs GCC 13 or newer; `build.sh` disables it for older versions) |
| `SRL_LIB_TAG`           | 0.9.2       | Specify the version/tag |

#### CyberwarriorX CDC

| Variable                        | Default Value | Description       |
|----------------------------------|---------------|-------------------|
| `INSTALL_CYBERWARRIORX_CDC_LIB` | 0             | 1 to enable       |

### Tools
- [ ] GCC 2.95.3 for SH2 **(Not tested)** : https://github.com/willll/Saturn-SDK-GCC-SH2/tree/gcc_2.95.3
- [ ] GCC 4.9.4 for SH2 **(Not tested)** : https://github.com/willll/Saturn-SDK-GCC-SH2/tree/gcc_4.9.4
- [x] GCC 8.4.0 for SH2 : https://github.com/willll/Saturn-SDK-GCC-SH2/tree/gcc_8.4.0
- [x] GCC 9.5.0 for SH2 : https://github.com/willll/Saturn-SDK-GCC-SH2/tree/gcc_9.5.0
- [x] GCC 10.4.0 for SH2 : https://github.com/willll/Saturn-SDK-GCC-SH2/tree/gcc_10.4.0
- [x] GCC 11.5.0 for SH2 : https://github.com/willll/Saturn-SDK-GCC-SH2/tree/gcc_11.5.0
- [x] GCC 12.4.0 for SH2 : https://github.com/willll/Saturn-SDK-GCC-SH2/tree/gcc_12.4.0
- [x] GCC 13.3.0 for SH2 : https://github.com/willll/Saturn-SDK-GCC-SH2/tree/gcc_13.3.0
- [x] GCC 14.2.0 for SH2 : https://github.com/willll/Saturn-SDK-GCC-SH2/tree/gcc_14.2.0
- [x] GCC 14.3.0 for SH2 : https://github.com/willll/Saturn-SDK-GCC-SH2/tree/gcc_14.3.0
- [x] GCC 14.4.0 for SH2 **(Default)** : https://github.com/willll/Saturn-SDK-GCC-SH2/tree/gcc_14.4.0
- [x] GCC 15.2.0 for SH2 : https://github.com/willll/Saturn-SDK-GCC-SH2/tree/gcc_15.2.0
- [x] GCC 15.3.0 for SH2 : https://github.com/willll/Saturn-SDK-GCC-SH2/tree/gcc_15.3.0
- [x] GCC 16.2.0 for SH2 : https://github.com/willll/Saturn-SDK-GCC-SH2/tree/gcc_16.2.0
- [ ] GDB for SH2 **(Not tested yet)**
- [x] GDB Multiarch
- [x] GCC 14.4.0 for M68K : https://github.com/willll/Saturn-SDK-GCC-M68K
- [x] CMake profile
- [x] schily-tools : ISO generation tools
- [x] Saturn-SDK-Tool-IPMaker : IP.BIN generation tool : https://github.com/willll/Saturn-SDK-Tool-IPMaker
- [x] satconv : Sega Saturn image convertor https://git.sr.ht/~ndiddy/satconv/
- [x] ftx : https://github.com/willll/ftx
- [x] Mednafen : Sega Saturn emulator (headless mode supported)
- [x] scu-dsp-asm : SCU DSP assembler https://github.com/buhman/scu-dsp-asm
- [x] CueMaker : CUE file generator


#### [SGL 3.02](SGL_3.02/README.md)
<details>

- [X] `SGL` **(patched)**
- [ ] `SGL Samples`
  - [x] `akira`
  - [x] `akira3`
  - [x] `demo_a`
  - [x] `demo_b`
  - [x] `demo_c`
  - [x] `demo_d`
  - [x] `demogun`
  - [x] `design1`
  - [x] `design2`
  - [x] `design3`
  - [x] `driving`
  - [x] `driving2`
  - [x] `fighting`
  - [x] `s_2_2`
  - [x] `s_3_2`
  - [x] `s_4_2`
  - [x] `s_4_3_1`
  - [x] `s_4_3_2`
  - [x] `s_4_3_3`
  - [x] `s_4_3_4`
  - [x] `s_4_5`
  - [x] `s_5_2`
  - [x] `s_6_3`
  - [x] `s_7_2`
  - [x] `s_7_4`
  - [x] `s_7_6`
  - [x] `s_8_8_1`
  - [x] `s_8_8_2`
  - [x] `s_8_8_3`
  - [x] `s_8_9_1`
  - [x] `s_8_9_2`
  - [x] `s_8_10_1`
  - [x] `s_8_10_2`
  - [x] `s_8_11`
  - [x] `s_8_12`
  - [x] `s_9_1`
  - [x] `s_10`
  - [x] `s_cd1`
  - [x] `s_cd2`
  - [x] `s_cd3`
  - [x] `s_cd4`
  - [x] `sampsnd1`
  - [x] `sampsnd2`
  - [ ] `sbklib` **(Not tested)**
  - [x] `sega2d_1`
  - [x] `sega3d_1`
  - [x] `sega3d_2`
  - [x] `sega3d_3`
  - [x] `shooting`
  - [x] `torus2`
  - [x] `torus3`
- [ ] `SGL Demos`
  - [ ] `biplane` **(Missing files in scroll folder)**
  - [ ] `cdda_sgl` **(Missing files in src folder)**
  - [x] `chrome`
  - [x] `flying`
</details>

#### SBL 6.01
<details>

- [ ] `SBL Libs`
  - [x] `blp`
  - [x] `cdc` **(copied from https://github.com/shicky256/sbl/tree/master/segalib/cdc)**
  - [x] `cmp`
  - [x] `csh`
  - [x] `dbg`
  - [x] `dma`
  - [x] `dsp` **TO BE VALIDATED**
  - [x] `gfs`
  - [x] `fld` **Converted from COFF**
  - [x] `int`
  - [x] `mem`
  - [x] `mpg`
  - [x] `mth` **(copied from https://github.com/shicky256/sbl/tree/master/segalib/mth)**
  - [ ] `pcm` **TO BE VALIDATED**
  - [x] `per` **(copied from https://github.com/shicky256/sbl/tree/master/segalib/per)**
  - [x] `scl` **(copied from https://github.com/shicky256/sbl/tree/master/segalib/scl)**
  - [ ] `snd` **TO BE VALIDATED**
  - [x] `spr` **(copied from https://github.com/shicky256/sbl/tree/master/segalib/spr)**
  - [x] `stm`
- [ ] `SBL Samples`
  - [ ] `abs` **(Not tested)**
  - [x] `bup`
  - [ ] `cof` **(Not tested)**
  - [x] `csh`
  - [x] `dbg`
    - [x] `smpdbg1`
  - [x] `dma`
    - [x] `dma0`
    - [x] `dma1`
    - [x] `dma2`
    - [x] `dma10`
    - [x] `dma12`
  - [ ] `dual` **(required or just sample code ?)**
  - [ ] `fld`
      - [ ] `smpfld01` **(Crash at runtime)**
  - [ ] `game` **(black screen at runtime)**
  - [ ] `game_cd` **(black screen at runtime)**
  - [ ] `gfs`
    - [ ] `smpgfs1a` **(Crash at runtime)**
    - [ ] `smpgfs1b` **(Crash at runtime)**
    - [ ] `smpgfs2` **(Crash at runtime)**
  - [ ] `lib` **(Not tested)**
  - [ ] `man` **(Not tested)**
  - [ ] `mem`
    - [ ] `smpmem0` **(Crash at runtime)**
    - [ ] `smpmem1` **(black screen at runtime)**
  - [ ] `mpg`
    - [ ] `smpmpg1`
  - [ ] `pcm`
    - [ ] `pcm2` **(Crash at runtime)**
    - [ ] `pcm3` **(black screen at runtime)**
    - [ ] `pcm4` **(black screen at runtime)**
    - [ ] `pcm5` **(Crash at runtime)**
    - [ ] `pcm13` **(black screen at runtime)**
  - [X] `per`
    - [ ] `smpclib` **(Not tested)**
    - [X] `smpper0` **(no output)**
    - [X] `smpper1` **(no output)**
    - [X] `smpper7` **(controls ?)**
    - [X] `smpper8`
    - [X] `smpper12`
  - [ ] `sblsgl`
    - [ ] `sblsgl00` **(Link errors)**
    - [ ] `sblsgl01` **(Link errors)**
    - [ ] `sblsgl02` **(Link errors)**
    - [ ] `sblsgl03` **(Link errors)**
    - [ ] `sblsgl04` **(Link errors)**
  - [x] `scl`
      - [x] `smpscl1`
      - [x] `smpscl3`
      - [x] `smpscl5`
  - [ ] `sgl`
    - [x] `demo_a`
    - [x] `demo_b`
    - [x] `demo_c`
    - [X] `s_2_2`
    - [X] `s_3_2`
    - [X] `s_4_2`
    - [X] `s_4_3_1`
    - [X] `s_4_3_2`
    - [x] `s_4_3_3`
    - [x] `s_4_3_4`
    - [ ] `s_4_5` **(black screen at runtime)**
    - [ ] `s_5_2` **(black screen at runtime)**
    - [ ] `s_6_3` **(black screen at runtime)**
    - [x] `s_7_2`
    - [x] `s_7_4`
    - [ ] `s_7_6` **(black screen at runtime)**
  - [ ] `snd`
    - [ ] `smpsnd1` **(Runtime ???)**
    - [ ] `smpsnd4` **(Runtime ???)**
    - [ ] `smpsnd5` **(Runtime ???)**
    - [ ] `smpsnd6` **(Runtime ???)**
  - [x] `spr`
    - [x] `spr2`
    - [x] `spr7`
    - [x] `spr8`
  - [ ] `stm`
    - [ ] `smpstm1` **(Crash at runtime)**
    - [ ] `smpstm2` **(Crash at runtime)**
  - [ ] `sys` **(Not tested)**
  - [ ] `tim`
    - [ ] `smp0` **(Crash at runtime)**
    - [ ] `smp1` **(Crash at runtime)**
  - [ ] `v_blank` **(Not tested)**
- [ ] `SBL Examples`
  - [ ] `backram` **(Not tested)**
    - [ ] `gnu` **(Not tested)**
  - [ ] `devcon96`
    - [ ] `3d` **(Not tested)**
    - [ ] `democoef` **(Not tested)**
    - [ ] `demodsp` **(Not tested)**
    - [ ] `demodual` **(Not tested)**
    - [ ] `demodul2` **(Not tested)**
    - [ ] `demodul3` **(Not tested)**
    - [ ] `demogour` **(Not tested)**
    - [ ] `demomist` **(Not tested)**
    - [ ] `demotb14` **(Not tested)**
    - [ ] `demowin` **(Not tested)**
    - [ ] `math` **(Not tested)**
    - [ ] `profile` **(Not tested)**
    - [ ] `util` **(Not tested)**
  - [ ] `dualcpu` **(Disabled)**
  - [ ] `gfsdemo` **(Not tested)**
  - [ ] `periphs` **(Not tested)**
  - [ ] `sgl` **(Disabled)**
</details>

#### SBL 6.3
<details>

SBL 6.2 with the binary-only libraries rebuilt from source, built with the image's SH2 GCC into ELF. It also ships SGL 3.20. Its file and folder names are lowercase, like SBL 6.01. See `$SATURN_SBL63/readme.md` for its makefiles and how to start a project.

- [x] `SBL Libs` : `$SATURN_SBL63/segalib/lib_elf` (includes the ADX audio libraries)
- [x] `SGL 3.20 Libs` : `$SATURN_SBL63/sgl/lib_elf`
- [ ] `SBL Samples` : 84 samples in `$SATURN_SBL63/segasmp`, output in each sample's `elf/` folder, 53 of the 83 programs work in Mednafen
  - [x] `bup`
  - [ ] `cpk`
    - [ ] `smpcpk12` **(Missing CPK movie files)**
    - [ ] `smpcpk2` **(Missing CPK movie files)**
    - [ ] `smpcpk3` **(Missing CPK movie files)**
    - [ ] `smpcpk4` **(Missing CPK movie files)**
    - [ ] `smpcpk5` **(Missing CPK movie files)**
    - [ ] `smpcpk6` **(Missing CPK movie files)**
    - [ ] `smpcpk7` **(Missing CPK movie files)**
    - [ ] `smpcpk8` **(Missing CPK movie files)**
    - [ ] `smpcpk9` **(Missing CPK movie files)**
    - [ ] `smpcpkax` **(Missing CPK movie files)**
  - [x] `csh` (No display, checked in RAM)
  - [x] `dbg`
    - [x] `smpdbg1`
  - [ ] `dma`
    - [x] `smpdma0` (No display, checked in RAM)
    - [x] `smpdma1` (No display, checked in RAM)
    - [x] `smpdma10` (No display, checked in RAM)
    - [x] `smpdma12` (No display, checked in RAM)
    - [ ] `smpdma2` **(Noise on screen)**
  - [x] `dual`
  - [x] `erm`
    - [x] `sample1`
  - [x] `fld`
    - [x] `smpfld01`
  - [x] `game`
  - [x] `game_cd`
  - [ ] `gfs`
    - [x] `smpgfs1a` (No display, checked in RAM)
    - [ ] `smpgfs1b` **(Missing data files)**
    - [ ] `smpgfs2` **(Missing data files)**
  - [x] `mem`
    - [x] `smpmem0` (No display, checked in RAM)
    - [x] `smpmem1` (No display, checked in RAM)
  - [ ] `mpg`
    - [ ] `smpmpg1` **(Needs the MPEG card)**
  - [ ] `pcm`
    - [ ] `3pcmt` **(Missing data files)**
    - [ ] `adpcm` **(Missing data files)**
    - [ ] `adxloop` **(Missing data files)**
    - [ ] `pcm2` **(Missing data files)**
    - [ ] `pcm3` **(Silent: its sound data was preloaded by the E7000 debugger)**
    - [x] `pcm4` (Sound only)
    - [ ] `pcm5` **(Missing data files)**
    - [ ] `smppcm21` **(Missing data files)**
    - [ ] `smppcm41` **(Missing data files)**
    - [ ] `xa` **(Missing data files)**
  - [x] `per`
    - [x] `getsys`
    - [x] `smpper0` (No display, checked in RAM)
    - [x] `smpper0a`
    - [x] `smpper1` (No display, checked in RAM)
    - [x] `smpper7`
    - [x] `smpper8`
    - [x] `v_gun`
  - [x] `sblsgl`
    - [x] `sblsgl00`
    - [x] `sblsgl01`
    - [x] `sblsgl02`
    - [x] `sblsgl03`
    - [x] `sblsgl04`
  - [x] `scl`
    - [x] `dblbmp`
    - [x] `dblline`
    - [x] `smpscl1`
    - [x] `smpscl3`
    - [x] `smpscl5`
  - [x] `sgl`
    - [x] `demo_a`
    - [x] `demo_b`
    - [x] `demo_c`
    - [x] `s_2_2`
    - [x] `s_3_2`
    - [x] `s_4_2`
    - [x] `s_4_3_1`
    - [x] `s_4_3_2`
    - [x] `s_4_3_3`
    - [x] `s_4_3_4`
    - [x] `s_4_5`
    - [x] `s_5_2`
    - [x] `s_6_3`
    - [x] `s_7_2`
    - [x] `s_7_4`
    - [x] `s_7_6`
  - [ ] `snd`
    - [ ] `smpsnd1` **(Sound driver not loaded: the E7000 debugger preloaded it)**
    - [ ] `smpsnd4` **(Sound driver not loaded: the E7000 debugger preloaded it)**
    - [ ] `smpsnd5` **(Sound driver not loaded: the E7000 debugger preloaded it)**
    - [ ] `smpsnd6` **(Sound driver not loaded: the E7000 debugger preloaded it)**
  - [ ] `spr`
    - [x] `smpspr2`
    - [ ] `smpspr7` **(Blue screen)**
    - [x] `smpspr8`
  - [ ] `stm`
    - [ ] `smpstm1` **(Missing data files)**
    - [ ] `smpstm2` **(Missing data files)**
  - [x] `sys` (Builds `ip.bin` only, nothing to run)
  - [x] `tim`
    - [x] `smp0` (No display, checked in RAM)
    - [x] `smp1` (No display, checked in RAM)
- [ ] `SGL 3.20 Samples` : 89 samples in `$SATURN_SBL63/sgl`, output in each sample's `elf/` folder, 69 work in Mednafen
  - [ ] `sample`
    - [x] `demo_a`
    - [x] `demo_b`
    - [x] `demo_c`
    - [x] `demo_d`
    - [x] `demogun`
    - [x] `design1`
    - [x] `design2`
    - [x] `design3`
    - [x] `s_10`
    - [x] `s_2_2`
    - [x] `s_3_2`
    - [x] `s_4_2`
    - [x] `s_4_3_1`
    - [x] `s_4_3_2`
    - [x] `s_4_3_3`
    - [x] `s_4_3_4`
    - [x] `s_4_5`
    - [x] `s_5_2`
    - [x] `s_6_3`
    - [x] `s_7_2`
    - [x] `s_7_4`
    - [x] `s_7_6`
    - [x] `s_8_10_1`
    - [x] `s_8_10_2`
    - [x] `s_8_11`
    - [x] `s_8_12`
    - [x] `s_8_8_1`
    - [x] `s_8_8_2`
    - [x] `s_8_8_3`
    - [x] `s_8_9_1`
    - [x] `s_8_9_2`
    - [x] `s_9_1`
    - [x] `s_cd1`
    - [x] `s_cd2`
    - [x] `s_cd3`
    - [ ] `s_cd4` **(Missing CD audio file `cdda1`)**
    - [x] `sampsnd1`
    - [x] `sampsnd2`
    - [x] `sbklib`
    - [ ] `smpcpk2` **(Missing CPK movie files)**
    - [ ] `smpcpk3` **(Missing CPK movie files)**
    - [ ] `smpcpk4` **(Missing CPK movie files)**
    - [ ] `smpcpk5` **(Missing CPK movie files)**
    - [ ] `smpcpk6` **(Missing CPK movie files)**
    - [ ] `smpcpk7` **(Missing CPK movie files)**
    - [ ] `smpcpk8` **(Missing CPK movie files)**
    - [ ] `smpcpk9` **(Missing CPK movie files)**
  - [x] `sample2`
    - [x] `sega2d_1`
    - [x] `sega3d_1`
    - [x] `sega3d_2`
    - [x] `sega3d_3`
  - [x] `sample3`
    - [x] `akira`
    - [x] `akira3`
    - [x] `camera`
    - [x] `driving`
    - [x] `driving2`
    - [x] `fighting`
    - [x] `shooting`
    - [x] `torus2`
    - [x] `torus3`
  - [ ] `sample4`
    - [x] `bitmap`
    - [ ] `cdda` **(Missing CD audio tracks)**
    - [x] `coloff`
    - [x] `expccalc`
    - [x] `grad`
    - [x] `linecol`
    - [x] `linscl`
      - [x] `truecol`
    - [ ] `pcm`
      - [ ] `seamless`
        - [ ] `all` **(Missing PCM data files)**
        - [ ] `basic` **(Missing PCM data files)**
        - [ ] `ff` **(Missing PCM data files)**
        - [ ] `pause` **(Missing PCM data files)**
      - [ ] `simple`
        - [ ] `all` **(Missing PCM data files)**
        - [ ] `gfs` **(Missing PCM data files)**
        - [ ] `mem` **(Missing PCM data files)**
        - [ ] `stm` **(Missing PCM data files)**
        - [ ] `xa` **(Missing PCM data files)**
    - [x] `rotatebg`
      - [x] `coef`
      - [x] `linecol`
    - [x] `shadow`
      - [x] `msb`
      - [x] `sprite`
    - [ ] `sound`
      - [x] `mapchg`
      - [ ] `sndtest` **(Menu only, no sound)**
    - [x] `spccalc`
      - [x] `cel`
      - [x] `dot`
    - [x] `spprio`
      - [x] `cel`
      - [x] `dot`
    - [x] `sprcc2bg`
      - [x] `apply`
      - [x] `basic`
    - [x] `window`
      - [x] `sprwin`
</details>

#### SDK Samples
<details>

- [x] `SDK Samples`
  - [x] `Basic`
  - [x] `Sprite`
  - [x] `Textured Sprite`
  - [ ] `CDBrowser`
</details>

#### [Jo Engine 2026.5](https://www.jo-engine.org/)
<details>

- [X] `Jo Engine`
- [X] `Jo Engine Samples`
  - [X] `demo1`
  - [X] `demo - homing laser`
  - [X] `demo - 2D storyboard`
  - [X] `demo - line scroll`
  - [X] `demo - 3D`
  - [X] `demo - map`
  - [X] `demo - 3D map`
  - [X] `demo - mode7`
  - [X] `demo - 3D - programmatically`
  - [X] `demo - mouse`
  - [X] `demo - multitap`
  - [X] `demo - 8bits tga`
  - [X] `demo - nbg2 font`
  - [X] `demo - advanced 3D`
  - [X] `demo - paint`
  - [X] `demo - audio`
  - [X] `demo - analog`
  - [X] `demo - printf`
  - [X] `demo - render to image`
  - [X] `demo - background`
  - [X] `demo - shooter`
  - [X] `demo - backup`
  - [X] `demo - simple water effect`
  - [X] `demo - bullet`
  - [X] `demo - software rendering`
  - [X] `demo - debug console`
  - [X] `demo - sonic`
  - [X] `demo - everydaycute`
  - [X] `demo - sprite animation`
  - [X] `demo - filesystem`
  - [X] `demo - tileset`
  - [X] `demo - gamepad`
  - [X] `demo - vdp2 plane`
  - [X] `demo - gouraud shading`
  - [x] `demo - video`
  - [X] `demo - hardcoded image`
  - [X] `demo - visual novel`
  - [X] `demo - voxel`
  - [ ] `demo - 3D camera` **(Not tested)**
  - [ ] `demo - 3D model` **(Not tested)**
  - [ ] `demo - 3D vertex animation` **(Not tested)**
  - [ ] `demo - 3D water` **(Not tested)**
  - [ ] `demo - analog - mission stick` **(Not tested)**
  - [ ] `demo - analog - wheel` **(Not tested)**
  - [ ] `demo - benchmark` **(Not tested)**
  - [ ] `demo - display modes` **(Not tested)**
  - [ ] `demo - environment mapping` **(Not tested)**
  - [ ] `demo - fighters` **(Not tested)**
  - [ ] `demo - first person shooter` **(Not tested)**
  - [ ] `demo - light gun` **(Not tested)**
  - [ ] `demo - minimal` **(Not tested)**
  - [ ] `demo - serial link` **(Not tested)**
  - [ ] `demo - transparency` **(Not tested)**
  - [ ] `demo - vcd card` **(Not tested)**
  - [ ] `demo - vdp2 map` **(Not tested)**
</details>

#### [Yaul Version 0.3.1](https://github.com/yaul-org/libyaul)
<details>

- [ ] `Yaul`
  - [X] `Yaul Library`
  - [ ] `Yaul Examples` (https://github.com/yaul-org/libyaul-examples)
    - [ ] `arp-comm` **(Needs an Action Replay cartridge: Mednafen's `-ss.cart ar4mp` needs its `satar4mp.bin` ROM, not in the image)**
    - [x] `bcl`
    - [x] `c++`
    - [x] `cd-block`
    - [x] `cpu-divu`
    - [x] `cpu-dmac`
    - [x] `cpu-dual`
    - [x] `cpu-frt`
    - [x] `cpu-wdt`
    - [x] `dbgio-font`
    - [x] `dbgio-menu`
    - [ ] `dbgio-usb-cart` **(Needs a USB dev cartridge: black screen in Mednafen)**
    - [x] `dma-queue`
    - [x] `dram-cart` (run Mednafen with `-ss.cart extram1` or `-ss.cart extram4`: otherwise it asks for the RAM cartridge)
    - [x] `fibers`
    - [ ] `fileserver` **(Disabled upstream)**
    - [x] `gamemath` (green screen: all tests pass)
    - [ ] `gdb` **(Waits for a GDB connection over a USB dev cartridge)**
    - [x] `mm-stats`
    - [ ] `netlink-template` **(Does not compile)**
    - [ ] `overlay` **(Does not compile)**
    - [x] `scsp-ponesound-pcm8` (press A to play)
    - [x] `scu-dsp`
    - [ ] `scu-timers` **(Disabled upstream)**
    - [x] `smpc-rtc`
    - [ ] `usb-cart` **(Needs a USB dev cartridge: black screen in Mednafen)**
    - [x] `vdp1-balls`
    - [x] `vdp1-drawing`
    - [x] `vdp1-interlace`
    - [x] `vdp1-mesh`
    - [x] `vdp1-mic3d`
    - [x] `vdp1-software-blending` (patched at build time: upstream passes NULL coords to `vdp1_env_preamble_populate`, which GCC 14 compiles to `abort()`)
    - [x] `vdp1-st-niccc`
    - [x] `vdp1-uv-coords`
    - [x] `vdp1-zoom-sprite`
    - [x] `vdp2-24bpp-bitmap`
    - [x] `vdp2-all-nbgs`
    - [x] `vdp2-back-screen`
    - [x] `vdp2-effect-tunnel`
    - [x] `vdp2-line-scroll`
    - [x] `vdp2-nbg0`
    - [x] `vdp2-normal-bitmap`
    - [x] `vdp2-rbg0-bitmap`
    - [x] `vdp2-rbg0`
    - [x] `vdp2-reduction-bitmap`
    - [x] `vdp2-special-function`
    - [x] `vdp2-zooming`
</details>

#### [SRL Version 0.9.2](https://github.com/ReyeMe/SaturnRingLib)
<details>

- [x] `SRL`
  - [x] `SRL Library` (Headers only, no static library)
  - [x] `SRL Samples` (https://github.com/ReyeMe/SaturnRingLib/tree/main/Samples)
    - [x] `CD - File reading`
    - [ ] `CD - Folders` **(Not tested)**
    - [ ] `Debug - Print` **(Not tested)**
    - [x] `Input - Analog`
    - [x] `Input - Gamepad`
    - [x] `Input - Gun`
    - [x] `Logs`
    - [x] `Makefile - pre and post build`
    - [x] `Math - Random`
    - [x] `Math - Random image`
    - [x] `SH2 - Slave`
    - [x] `SMPC - Clock`
    - [x] `Sound - CDDA`
    - [ ] `Sound - CDDA (simple)` **(Not tested)**
    - [x] `Sound - PCM`
    - [x] `SRL - Event`
    - [x] `STL`
    - [ ] `TestProject` **(Not tested)**
    - [ ] `VDP1 - 2D Sprite sphere` **(Not tested)**
    - [x] `VDP1 - 3D - Animation`
    - [x] `VDP1 - 3D - Flat teapot`
    - [x] `VDP1 - 3D - Smooth teapot`
    - [ ] `VDP1 - Cinepak` **(Not tested)**
    - [x] `VDP1 - Clipping`
    - [x] `VDP1 - Distorted sprite`
    - [x] `VDP1 - Gouraud`
    - [x] `VDP1 - Interactive polygon`
    - [x] `VDP1 - Lines`
    - [x] `VDP1 - Sprite effects`
    - [x] `VDP1 - Sprites`
    - [x] `VDP2 - Bmp2Tile`
    - [ ] `VDP2 - ColorCalc` **(Not tested)**
    - [x] `VDP2 - Layers`
    - [x] `VDP2 - RBG0 Rotation`
</details>

## Misc Notes

- [RetroReversing Guide](https://github.com/RetroReversing/retroReversing/tree/master/pages/consoles/saturn)
- [Boost Preprocessor Introduction](https://www.boost.org/doc/libs/1_76_0/libs/preprocessor/doc/AppendixA-AnIntroductiontoPreprocessorMetaprogramming.html)

---

## License

The [license](LICENSE) covers only the original work of this project. SEGA's files (SGL, SBL, their samples and the Saturn BIOS) and the third-party software stay under the copyright and the license of their owners. This project is not affiliated with or endorsed by SEGA.
