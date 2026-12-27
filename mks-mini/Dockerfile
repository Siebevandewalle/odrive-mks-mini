# Builds the MKS ODrive MINI firmware with the tools of its time (2020), whatever the host has.
# Run ./mks-mini/build.sh rather than this directly: the firmware lands in Firmware/build/.
FROM ubuntu:20.04

# tup 0.7.8 (ODrive's build system); Python 3.8 with PyYAML 5.3, Jinja2 2.10 and jsonschema 3.2
# (ODrive's code generator); git (the firmware version comes from `git describe`).
RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        bzip2 ca-certificates curl git make python3 python3-jinja2 python3-jsonschema \
        python3-yaml tup \
    && rm -rf /var/lib/apt/lists/*

# The compiler Makerbase built their 0.5.1 with, as recorded in their ODriveFirmware.elf.
# The checksum is of Arm's own download, whose MD5 matches the one Arm published.
ARG GCC=gcc-arm-none-eabi-7-2018-q2-update
ARG GCC_SHA256=bb17109f0ee697254a5d4ae6e5e01440e3ea8f0277f2e8169bf95d07c7d5fe69
RUN curl -fsSL -o /tmp/gcc.tar.bz2 \
        "https://developer.arm.com/-/media/Files/downloads/gnu-rm/7-2018q2/${GCC}-linux.tar.bz2" \
    && echo "${GCC_SHA256}  /tmp/gcc.tar.bz2" | sha256sum -c - \
    && tar -xjf /tmp/gcc.tar.bz2 -C /opt \
    && rm /tmp/gcc.tar.bz2
ENV PATH=/opt/${GCC}/bin:$PATH

# The repo is mounted at /src. tup normally watches the build through FUSE, which a container
# lacks: it writes the build as a plain shell script instead, which then runs. That script
# builds from scratch and its outputs are plain files to tup, so every build first removes
# tup's database and the previous outputs (all git-ignored), then makes a new database.
WORKDIR /src/Firmware
CMD ["sh", "-c", "rm -rf .tup autogen build tup_build.sh && tup init && tup generate tup_build.sh && ./tup_build.sh"]
