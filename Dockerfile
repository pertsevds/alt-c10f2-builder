FROM registry.altlinux.org/alt/base:c10f2

SHELL ["/bin/bash", "-xueo", "pipefail", "-c"]

ARG TARGETARCH

ENV LANG="C.UTF-8"

# Install dependencies
RUN --mount=type=cache,target=/var/cache/apt,sharing=locked,id=apt-cache-"$TARGETARCH" \
    mkdir -p /var/lib/apt/lists/partial /var/cache/apt/archives/partial \
    && sed -i '/^[[:space:]]*rpm .*i586/d' \
        /etc/apt/sources.list.d/altsp.list \
    && apt-get update \
    && apt-get dist-upgrade -y \
    && apt-get install -y \
        ca-certificates curl git gear hasher hasher-priv gear-uupdate \
        python3 sudo wget procps make pkg-config rpm-build \
        tar unzip xz gzip bzip2 findutils shadow-utils \
    && useradd -m builder && hasher-useradd builder \
    && rm -rf /var/lib/apt/lists/* \
    && rm -Rf /usr/share/doc && rm -Rf /usr/share/man

# Retain APT directories after list cleanup and outside the build cache mount.
RUN mkdir -p /var/lib/apt/lists/partial /var/cache/apt/archives/partial

# Docker's x86_64 emulation needs procfs to run the Rust toolchain in the chroot.
RUN printf 'proc /proc proc nosuid,nodev,noexec 0 0\n' >> /etc/hasher-priv/fstab && \
    printf 'allowed_mountpoints=/proc\n' >> /etc/hasher-priv/user.d/builder

ENTRYPOINT ["/bin/bash"]
