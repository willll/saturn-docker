# Sources :
# * https://github.com/misterkun-io/Toolchain_MiSTer

# * https://github.com/vbt1/Saturn-SDK-GCC-SH2
# * https://github.com/willll/Saturn-SDK-GCC-SH2
# * https://github.com/SaturnSDK/Saturn-SDK-GCC-SH2

# * https://github.com/willll/Saturn-SDK-GCC-M68K

# * https://github.com/shicky256/SaturnDev

# * https://github.com/johannes-fetz/joengine

# * https://github.com/SaturnSDK/Saturn-SDK-SGL

# * https://github.com/Pixinn/docker-vbcc-amiga

# * https://github.com/yaul-org/libyaul
# * https://github.com/yaul-org/libyaul-docker
# * https://github.com/yaul-org/libyaul-examples

# * https://github.com/ReyeMe/SaturnRingLib

# * http://vberthelot.free.fr/SX/satdev/Tools.html

# * https://github.com/buhman/scu-dsp-asm

FROM ubuntu:noble AS linux

SHELL ["/bin/bash", "-c"]

# Environment Variable
ENV DEBIAN_FRONTEND=noninteractive

ENV TERM=xterm

ENV SATURN_ROOT=/opt/saturn
ENV SATURN_SGL=$SATURN_ROOT/sgl
ENV SATURN_SBL=$SATURN_ROOT/sbl
ENV SATURN_CMAKE=$SATURN_ROOT/CMake
ENV SATURN_JOENGINE=$SATURN_ROOT/joengine
ENV SATURN_YAUL=$SATURN_ROOT/yaul
ENV SATURN_SRL=$SATURN_ROOT/SaturnRingLib
ENV SATURN_CYBERWARRIORX=$SATURN_ROOT/cyberwarriorx
ENV SATURN_CYBERWARRIORX_CDC=$SATURN_CYBERWARRIORX/cdc
ENV SATURN_CD=$SATURN_ROOT/cd_resources
ENV SATURN_SAMPLES=$SATURN_ROOT/samples
ENV SATURN_IPMAKER=$SATURN_ROOT/IPMaker
ENV SATURN_SATCONV=$SATURN_ROOT/satconv
ENV SATURN_COMMON=$SATURN_ROOT/common
ENV SATURN_MEDNAFEN=$SATURN_ROOT/mednafen
ENV SATURN_SCU_DSP=$SATURN_ROOT/scu-dsp
ENV SATURN_FTX=$SATURN_ROOT/ftx
ENV SATURN_TMP=$SATURN_ROOT/tmp

ENV PWD=$SATURN_TMP

ENV RELSRCDIR=./toolchain/source
ENV QTIFWDIR=./installer

ENV BOOST_ROOT=/opt/lib/boost
ENV BOOSTROOT=$BOOST_ROOT
ENV BOOST_INCLUDEDIR=$BOOST_ROOT/include
ENV BOOST_LIBRARYDIR=$BOOST_ROOT/lib
ENV Boost_NO_SYSTEM_PATHS="ON"

ENV CTEMPLATE_ROOT=/opt/lib/Ctemplate

ARG MAKEFLAGS_ARG="-j 1"
ENV MAKEFLAGS=$MAKEFLAGS_ARG

ARG UNAME=ubuntu
ARG UID=1000
ARG GID=1000
ENV UNAME=$UNAME
ENV HOME=/home/$UNAME

# Add a non-root user and group; the base image's ubuntu user would keep its own UID/GID
RUN userdel -r ubuntu \
    && groupadd -g $GID -o $UNAME \
    && useradd -m -u $UID -g $GID -o -s /bin/bash $UNAME \
    && usermod -a -G root,adm,dialout,cdrom,floppy,sudo,audio,dip,video,plugdev $UNAME \
    && echo "$UNAME ALL=(ALL) NOPASSWD: ALL" >> /etc/sudoers \
    && chown -R $UNAME:$UNAME /home/$UNAME /opt /etc/environment /tmp \
    && echo 'root:root' | chpasswd
RUN apt-get update \
    && apt-get install -y locales \
    && rm -r /var/lib/apt/lists/*

# Set System Locales
RUN sed -i 's/^# \?en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen \
    && locale-gen
ENV LANG=en_US.UTF-8
ENV LANGUAGE=en_US:en
ENV LC_ALL=en_US.UTF-8

# Core Development Packages
RUN apt-get update \
    && apt-get install --no-install-recommends -y \
    build-essential git nano unzip wget \
    ca-certificates dos2unix gpg bison \
    curl texinfo autotools-dev automake \
    cmake shtool intltool libtool gettext \
    autogen autoconf-archive xutils-dev \
    clang-tidy clang-format cppcheck \
    xorriso doxygen ninja-build \
    python3-pip python-is-python3 openssh-server \
    rsync zip pipx libgmp-dev libmpfr-dev sox \
    libsox-fmt-mp3 pkg-config \
    libftdi1-dev libusb-1.0-0-dev libudev-dev \
    usbutils ripgrep socat bubblewrap gdb-multiarch \
    ## Make sure we leave any X11 related library behind
    && apt-get purge -y 'libx11*' x11-common libxt6 \
    ## Reinstall SDL2 for Mednafen
    && apt-get install --no-install-recommends -y \
    libsdl2-2.0-0 libflac-dev libgl1 libopengl0 libglib2.0-0 xvfb \
    && apt autoremove -y --purge \
    && rm -r /var/lib/apt/lists/*

# Base Directories
RUN for directory in ${SATURN_ROOT} ${SATURN_SGL} ${SATURN_SBL} \
    ${SATURN_CMAKE} ${SATURN_JOENGINE} ${SATURN_YAUL} \
    ${SATURN_TMP} "${SATURN_CD}" "${SATURN_SAMPLES}" \
    "${SATURN_IPMAKER}" "${SATURN_SATCONV}" "${SATURN_COMMON}" \
    "${SATURN_CYBERWARRIORX_CDC}" "${SATURN_SRL}" "${SATURN_SCU_DSP}" "${SATURN_FTX}"; \
    do mkdir -p "$directory" && chmod -R 777 "$directory"; done

RUN chown -R $UNAME:$UNAME "${SATURN_ROOT}"

# Establish the operating directory of OpenSSH
RUN mkdir -p /var/run/sshd

# For remote connection (VS Code)
RUN echo 'PermitRootLogin yes' >> /etc/ssh/sshd_config \
    && echo 'PermitEmptyPasswords yes' >> /etc/ssh/sshd_config \
    && echo 'PasswordAuthentication yes' >> /etc/ssh/sshd_config \
    && echo 'Port 22' >> /etc/ssh/sshd_config \
    && rm -f /etc/ssh/ssh_host_* # startup.sh makes them: keys in a public image are not secret

# SSH login fix
RUN sed 's@session\s*required\s*pam_loginuid.so@session optional \
    pam_loginuid.so@g' -i /etc/pam.d/sshd

# Authorize SSH Host
RUN mkdir -p /root/.ssh && \
    chmod 0700 /root/.ssh /etc/ssh/*

# Add the keys and set permissions
ARG ssh_pub_key
RUN echo "$ssh_pub_key" > /root/.ssh/id_rsa.pub && \
    chmod 600 /root/.ssh/id_rsa.pub && \
    cat /root/.ssh/id_rsa.pub >> /root//.ssh/authorized_keys && \
    chmod 700 /root/.ssh && chmod 600 /root/.ssh/authorized_keys

USER $UNAME

WORKDIR "${SATURN_ROOT}"

# pipx setup
RUN pipx ensurepath && pipx completions

FROM linux AS tools

ARG INSTALL_BOOST_LIB=1
ARG FTX_TAG=v1.2
ARG MEDNAFEN_TAG=v.02
# sha256 of the mednafen binary of MEDNAFEN_TAG: change both together
ARG MEDNAFEN_SHA256=87f12eb08df338a0a6ef8199290165820f2846ea648ca4d559a55bd68e1bf675
USER root
COPY --chown=$UNAME:$UNAME Resources/Install/ $SATURN_TMP/Install/
RUN bash "$SATURN_TMP/Install/build-tools.sh"
USER $UNAME
ENV PATH="$PATH:$SATURN_SATCONV:$SATURN_FTX:$SATURN_SCU_DSP:$SATURN_MEDNAFEN"
ENV MEDNAFEN_HOME="$SATURN_MEDNAFEN"
ENV SDL_VIDEODRIVER="dummy"
ENV DISPLAY=":0"

# Clean up
USER root
RUN rm -rf "${SATURN_TMP:?}/"*
USER $UNAME

#
# Install base tools
#

# GCC_VERSION_ARG : dl-SDK.sh clones branch gcc_$GCC_VERSION_ARG from https://github.com/willll/Saturn-SDK-GCC-SH2/branches
ARG GCC_VERSION_ARG=14.4.0
ENV GCC_VERSION=$GCC_VERSION_ARG

ARG NCPU=1
ARG CREATEINSTALLER="NO"

ENV BUILDMACH=i686-pc-linux-gnu
ENV HOSTMACH=i686-pc-linux-gnu

COPY --chown=$UNAME:$UNAME Resources/Toolchain/* $SATURN_TMP/

WORKDIR "${SATURN_TMP}"

FROM tools AS m68k

#
# Motorola 68EC000 (SCSP) compiler
#

ARG INSTALL_M68K_GCC=0

ENV ROOTDIR=$PWD/m68k_toolchain
ENV SRCDIR=$ROOTDIR/source
ENV BUILDDIR=$ROOTDIR/build
ENV INSTALLDIR=$SATURN_ROOT/m68k_toolchain
ENV SYSROOTDIR=$INSTALLDIR/sysroot
ENV DOWNLOADDIR=$ROOTDIR/download

ENV BUILD_FOLDER="${SATURN_TMP}/m68k"

ENV BINUTILS_CFLAGS=""
ENV GCC_BOOTSTRAP_FLAGS=""
ENV GCC_FINAL_FLAGS=""

RUN ./dl-m68k.sh \
    && ./build-m68k-elf.sh \
    && rm -rf "${BUILD_FOLDER:?}" "${ROOTDIR:?}"

FROM m68k AS sh2

#
# Hitashi SH2 compiler
#

ENV SRCDIR=$PWD/toolchain/source
ENV BUILDDIR=$PWD/toolchain/build
ENV INSTALLDIR=$SATURN_ROOT/toolchain
ENV SYSROOTDIR=$INSTALLDIR/sysroot
ENV ROOTDIR=$PWD/toolchain
ENV DOWNLOADDIR=$PWD/toolchain/download

ENV BINUTILS_CFLAGS="-s"
ENV GCC_BOOTSTRAP_FLAGS="--with-cpu=m2"
ENV GCC_FINAL_FLAGS="--with-cpu=m2 --with-sysroot=$SYSROOTDIR"

ENV BUILD_FOLDER="${SATURN_TMP}/elf"

# MPFR 4.2.x tarballs are generated by automake 1.17; noble ships 1.16, so let the SDK build 1.17
ENV REQUIRED_AUTOMAKE_VERSION=1.17

# Clean up in the same layer: a later one would not make the image smaller
RUN ./dl-SDK.sh \
    && ./build-SDK-elf.sh \
    && rm -rf "${SATURN_TMP:?}/"*

# Set GCC env variables and flags (no empty path element: it would mean the current folder)
ENV PROGRAM_PREFIX=sh-elf-
ENV TARGETMACH=sh-elf
ENV OBJFORMAT=ELF
ENV CXXFLAGS=""
ENV LD_LIBRARY_PATH="${INSTALLDIR}/lib:${INSTALLDIR}/sh-elf/lib"
ENV CPATH="${INSTALLDIR}/include"
ENV COMPILER_PATH="${INSTALLDIR}/include"
ENV C_INCLUDE_PATH="${INSTALLDIR}/include"
ENV CPLUS_INCLUDE_PATH="${INSTALLDIR}/include"
ENV CC=${INSTALLDIR}/bin/${PROGRAM_PREFIX}gcc
ENV CXX=${INSTALLDIR}/bin/${PROGRAM_PREFIX}g++
ENV AR=${INSTALLDIR}/bin/${PROGRAM_PREFIX}ar
ENV AS=${INSTALLDIR}/bin/${PROGRAM_PREFIX}as
ENV LD=${INSTALLDIR}/bin/${PROGRAM_PREFIX}ld
ENV RANLIB=${INSTALLDIR}/bin/${PROGRAM_PREFIX}ranlib
ENV OBJCOPY=${INSTALLDIR}/bin/${PROGRAM_PREFIX}objcopy

# Set PATH to access compilers
ENV PATH="${INSTALLDIR}/bin:${PATH}"

# Copy CMake configuration files
COPY --chown=$UNAME:$UNAME Resources/CMake/* $SATURN_CMAKE/

# Copy common files for all the projects
COPY --chown=$UNAME:$UNAME Resources/Common/* $SATURN_COMMON/

# Install Files for ISO creation
COPY --chown=$UNAME:$UNAME Resources/CD $SATURN_CD

# CMAKE variables
ENV CMAKE_MODULE_PATH=${SATURN_CMAKE}

# Add GCC SH2 to alternatives
# RUN update-alternatives --install /usr/bin/gcc gcc "${CC}" 100 \
#                        --slave /usr/bin/g++ g++ "${CXX}"

#
# LIBRARIES SETUP
#

ARG BUILD_TYPE_ARG=Release
ENV BUILD_TYPE=$BUILD_TYPE_ARG

FROM sh2 AS sgl

#
# Install SGL
#

ARG INSTALL_SGL_LIB=1
ARG INSTALL_SGL_SAMPLES=1
# Declared here, not in the sbl stage: build-sgl302.sh needs it, and later stages inherit it
ARG INSTALL_SBL_LIB=1

ENV SEGASGL=${SATURN_SGL}

WORKDIR "${SATURN_TMP}"

COPY --chown=$UNAME:$UNAME Resources/dl-sgl302.sh $SATURN_TMP
COPY --chown=$UNAME:$UNAME Resources/build-sgl302.sh $SATURN_TMP
COPY --chown=$UNAME:$UNAME Resources/sgl302.patch $SATURN_TMP
RUN $SATURN_TMP/dl-sgl302.sh \
    && $SATURN_TMP/build-sgl302.sh $SATURN_SGL \
    && rm -f "${SATURN_TMP:?}"/*.zip

FROM sgl AS sbl

#
# Install SBL 6.01
#

ARG INSTALL_SBL_SAMPLES=1
ARG INSTALL_SBL_EXAMPLES=1

ENV SEGALIB=${SATURN_SBL}/segalib
ENV SEGASMP=${SATURN_SBL}/segasmp

COPY --chown=$UNAME:$UNAME Resources/sbl6/segalib $SATURN_TMP/sbl6_/segalib
COPY --chown=$UNAME:$UNAME Resources/sbl6/segasmp $SATURN_TMP/sbl6_/segasmp
COPY --chown=$UNAME:$UNAME Resources/dl-sbl6.sh Resources/build-sbl6-lib.sh \
    Resources/build-sbl6-samples.sh Resources/sbl6.patch $SATURN_TMP/
# Clean up in the same layer: a later one would not make the image smaller
RUN $SATURN_TMP/dl-sbl6.sh \
    && $SATURN_TMP/build-sbl6-lib.sh \
    && $SATURN_TMP/build-sbl6-samples.sh \
    && rm -rf "${SATURN_TMP:?}"/*sbl6*

# SBL 6.01 examples
COPY --chown=$UNAME:$UNAME Resources/sbl6/examples $SATURN_TMP/sbl6_/examples
COPY --chown=$UNAME:$UNAME Resources/dl-sbl6-examples.sh Resources/build-sbl6-examples.sh \
    Resources/sbl6_examples.patch $SATURN_TMP/
RUN $SATURN_TMP/dl-sbl6-examples.sh \
    && $SATURN_TMP/build-sbl6-examples.sh \
    && rm -rf "${SATURN_TMP:?}"/*sbl6* "${SATURN_TMP:?}"/examples*

#
# Install SGL samples
#

COPY --chown=$UNAME:$UNAME Resources/sgl $SATURN_TMP/sgl_
COPY --chown=$UNAME:$UNAME Resources/build-sgl302-samples.sh $SATURN_TMP
RUN $SATURN_TMP/build-sgl302-samples.sh $SATURN_SGL \
    && rm -rf "${SATURN_TMP:?}/"*

FROM sbl AS sbl63

#
# Install SBL 6.3 (with its SGL 3.20), next to SBL 6.01
#

ARG INSTALL_SBL63_LIB=1
ARG INSTALL_SBL63_SAMPLES=1

ENV SATURN_SBL63=$SATURN_ROOT/sbl63

COPY --chown=$UNAME:$UNAME Resources/dl-sbl63.sh $SATURN_TMP
COPY --chown=$UNAME:$UNAME Resources/build-sbl63.sh $SATURN_TMP
RUN $SATURN_TMP/dl-sbl63.sh \
    && $SATURN_TMP/build-sbl63.sh
USER root
RUN rm -f "${SATURN_TMP:?}/dl-sbl63.sh" "${SATURN_TMP:?}/build-sbl63.sh"
USER $UNAME

FROM sbl63 AS sbl-samples

#
# Samples
#

ARG INSTALL_SATURNSDK_SAMPLES=1

COPY --chown=$UNAME:$UNAME Resources/dl-SaturnSDK-samples.sh $SATURN_SAMPLES
COPY --chown=$UNAME:$UNAME Resources/build-SaturnSDK-samples.sh $SATURN_SAMPLES
RUN $SATURN_SAMPLES/dl-SaturnSDK-samples.sh
COPY --chown=$UNAME:$UNAME Resources/Samples $SATURN_SAMPLES
RUN $SATURN_SAMPLES/build-SaturnSDK-samples.sh \
    && true
USER root
RUN rm -rf "${SATURN_TMP:?}/"*
USER $UNAME

FROM sbl-samples AS joengine

#
# Install Jo Engine
#

ARG INSTALL_JO_ENGINE_LIB=1
ARG INSTALL_JO_ENGINE_SAMPLES=1
ARG JO_ENGINE_TAG=v2026.5

ENV JO_COMPILE_USING_SGL=1
ENV JO_COMPILE_WITH_FS_MODULE=1
#ENV JO_COMPILE_WITH_CONSOLE_SUPPORT=1
ENV JO_COMPILE_WITH_FAST_BUT_LESS_ACCURATE_MATH=1
ENV JO_COMPILE_WITH_VIDEO_MODULE=1
ENV JO_COMPILE_WITH_BACKUP_MODULE=1
ENV JO_COMPILE_WITH_SOFTWARE_RENDERER_MODULE=1
ENV JO_COMPILE_WITH_AUDIO_MODULE=1
ENV JO_COMPILE_WITH_3D_MODULE=1
ENV JO_COMPILE_WITH_STORYBOARD_MODULE=1
ENV JO_COMPILE_WITH_PSEUDO_MODE7_MODULE=1
ENV JO_COMPILE_WITH_EFFECTS_MODULE=1
ENV JO_COMPILE_WITH_PRINTF_MODULE=1
ENV JO_COMPILE_WITH_SPRITE_HASHTABLE=1
ENV JO_COMPILE_WITH_RAM_CARD_MODULE=1
ENV JO_COMPILE_WITH_DUAL_CPU_MODULE=1

COPY --chown=$UNAME:$UNAME Resources/dl-joengine.sh "$SATURN_TMP"
COPY --chown=$UNAME:$UNAME Resources/build-joengine.sh "$SATURN_TMP"
COPY --chown=$UNAME:$UNAME Resources/jo-engine/jo_engine_makefile "$SATURN_TMP"
COPY --chown=$UNAME:$UNAME Resources/build-joengine-samples.sh "$SATURN_TMP"
RUN "$SATURN_TMP/dl-joengine.sh" \
    && "$SATURN_TMP/build-joengine.sh" \
    && "$SATURN_TMP/build-joengine-samples.sh" \
    && rm -rf "${SATURN_TMP:?}/"*

FROM joengine AS yaul

#
# Install Yaul
#

ARG INSTALL_YAUL_LIB_ARG=1
ENV INSTALL_YAUL_LIB=$INSTALL_YAUL_LIB_ARG
ARG INSTALL_YAUL_SAMPLES=1
ARG YAUL_TAG=0.3.1
ARG YAUL_EXAMPLES_COMMIT_SHA=66b648eb059bb8bb7392eac70821605a68205b85

# Yaul settings, needed by the library and by every Yaul project (ENV: docker exec sees them too)
ENV YAUL_INSTALL_ROOT=$SATURN_YAUL
ENV YAUL_SH_TOOLCHAIN=$INSTALLDIR
ENV YAUL_ARCH_SH_PREFIX=$TARGETMACH
ENV YAUL_PROG_SH_PREFIX=
ENV YAUL_68K_TOOLCHAIN=
ENV YAUL_ARCH_M68K_PREFIX=m68keb-elf
ENV YAUL_BUILD_ROOT=$SATURN_TMP/yaul/libyaul
ENV YAUL_BUILD=build
ENV YAUL_OPTION_MALLOC_IMPL=tlsf
ENV DEBUG_RELEASE=1
ENV MAKE_ISO_XORRISOFS=/usr/bin/xorrisofs
ENV MAKE_ISO_XORRISO=/usr/bin/xorriso

COPY --chown=$UNAME:$UNAME Resources/dl-yaul.sh "$SATURN_TMP"
RUN "$SATURN_TMP/dl-yaul.sh"
COPY --chown=$UNAME:$UNAME Resources/yaul/ "$SATURN_TMP/yaul/"
COPY --chown=$UNAME:$UNAME Resources/build-yaul.sh "$SATURN_TMP"
RUN "$SATURN_TMP/build-yaul.sh"
COPY --chown=$UNAME:$UNAME Resources/build-yaul-examples.sh $SATURN_TMP
RUN "$SATURN_TMP/build-yaul-examples.sh" \
    && rm -rf "${SATURN_TMP:?}/"*

# TODO : Add https://github.com/ijacquez/saturn-compos.git

FROM yaul AS cdc

#
# CyberWarriorX's CDC Library : Reverse-engineering of the Sega's CDC library
#

ARG INSTALL_CYBERWARRIORX_CDC_LIB=0

COPY --chown=$UNAME:$UNAME Resources/CyberWarriorX-CDC/dl-CyberWarriorX-CDC.sh "$SATURN_TMP"
RUN "$SATURN_TMP/dl-CyberWarriorX-CDC.sh"
COPY --chown=$UNAME:$UNAME Resources/CyberWarriorX-CDC/CMakeLists.txt "$SATURN_CYBERWARRIORX_CDC"
COPY --chown=$UNAME:$UNAME Resources/CyberWarriorX-CDC/build-CyberWarriorX-CDC.sh "$SATURN_TMP"
RUN "$SATURN_TMP/build-CyberWarriorX-CDC.sh" $SATURN_CYBERWARRIORX_CDC

FROM cdc AS srl

#
# SRL : Easy to use SGL wrapper written in C++
#

ARG INSTALL_SRL_LIB=1
ARG SRL_LIB_TAG=0.9.2

COPY --chown=$UNAME:$UNAME Resources/SRL/dl-SRL.sh "$SATURN_TMP"
COPY --chown=$UNAME:$UNAME Resources/SRL/build-SRL.sh "$SATURN_TMP"
RUN "$SATURN_TMP/dl-SRL.sh" \
    && "$SATURN_TMP/build-SRL.sh"

ENV SRL_INSTALL_ROOT=$SATURN_SRL

FROM srl AS end

# MAKEFLAGS_ARG is for building the image: parallel make breaks some projects (SRL, Yaul examples)
ENV MAKEFLAGS=

# test.sh reads these to know which samples must be there
ENV INSTALL_SGL_LIB=$INSTALL_SGL_LIB INSTALL_SGL_SAMPLES=$INSTALL_SGL_SAMPLES \
    INSTALL_SBL_LIB=$INSTALL_SBL_LIB INSTALL_SBL_SAMPLES=$INSTALL_SBL_SAMPLES \
    INSTALL_SBL_EXAMPLES=$INSTALL_SBL_EXAMPLES \
    INSTALL_SBL63_LIB=$INSTALL_SBL63_LIB INSTALL_SBL63_SAMPLES=$INSTALL_SBL63_SAMPLES \
    INSTALL_SATURNSDK_SAMPLES=$INSTALL_SATURNSDK_SAMPLES \
    INSTALL_JO_ENGINE_LIB=$INSTALL_JO_ENGINE_LIB INSTALL_JO_ENGINE_SAMPLES=$INSTALL_JO_ENGINE_SAMPLES \
    INSTALL_YAUL_SAMPLES=$INSTALL_YAUL_SAMPLES INSTALL_SRL_LIB=$INSTALL_SRL_LIB

# Set Volume and Workdir
VOLUME /saturn
WORKDIR /saturn

# Bash Settings
RUN echo "export HISTTIMEFORMAT='%d/%m/%y %T '" >> ~/.bashrc \
    && echo "export PS1='\[\e[0;36m\]\u\[\e[0m\]@\[\e[0;33m\]\h\[\e[0m\]:\[\e[0;35m\]\w\[\e[0m\]\$ '" >> ~/.bashrc \
    && echo "alias ll='ls -lah'" >> ~/.bashrc \
    && echo "alias ls='ls --color=auto'" >> ~/.bashrc

# Freeze environment variables for SSH login
RUN "$SATURN_COMMON/set_env.sh"

USER root

# Metadata Params
ARG BUILD_DATE
ARG VCS_REF
ARG BUILD_VERSION

# Metadata
LABEL \
    org.label-schema.schema-version="1.0" \
    org.label-schema.vendor="willll" \
    org.opencontainers.image.authors="willll" \
    org.label-schema.name="willll/saturn-docker" \
    org.label-schema.description="SH2 SuperH Compiler" \
    org.label-schema.url="https://github.com/willll/saturn-docker" \
    org.label-schema.vcs-url="https://github.com/willll/saturn-docker.git" \
    org.label-schema.build-date=$BUILD_DATE \
    org.label-schema.vcs-ref=$VCS_REF \
    org.label-schema.version=$BUILD_VERSION \
    org.label-schema.docker.cmd="docker run -it -p 127.0.0.1:2222:22 --rm -v \$(pwd):/saturn saturn-docker"

ENTRYPOINT ["/opt/saturn/common/startup.sh"]

EXPOSE 22
# startup.sh already started sshd: keep the container alive
CMD ["sleep", "infinity"]
