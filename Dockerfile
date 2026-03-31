ARG NS3_VERSION=3.47
ARG NS3_ALLINONE_URL=https://www.nsnam.org/releases/ns-allinone-3.47.tar.bz2
ARG BUILD_DATE
ARG VCS_REF

FROM ubuntu:22.04 AS builder

ARG NS3_VERSION
ARG NS3_ALLINONE_URL
ARG BUILD_DATE
ARG VCS_REF

ENV DEBIAN_FRONTEND=noninteractive

# Core requirements from ns-3 installation docs (Linux + quick start)
RUN apt-get update && apt-get install -y --no-install-recommends \
    bzip2 \
    ca-certificates \
    cmake \
    g++ \
    git \
    ninja-build \
    pkg-config \
    python3 \
    python3-dev \
    python3-pip \
    tar \
    wget \
    && rm -rf /var/lib/apt/lists/*

# ns3 wrapper refuses to run as root, so create a regular user
RUN useradd -m -s /bin/bash ns3
USER ns3
WORKDIR /home/ns3
ENV PATH="/home/ns3/.local/bin:${PATH}"

ENV NS3_VERSION=${NS3_VERSION}
ENV NS3_ALLINONE_TARBALL=ns-allinone-${NS3_VERSION}.tar.bz2
ENV NS3_ALLINONE_URL=${NS3_ALLINONE_URL}

# Python bindings requirement for ns-3.45+ per official Linux installation docs
RUN python3 -m pip install --user --no-cache-dir cppyy==3.5.0

RUN wget -q "${NS3_ALLINONE_URL}" \
    && tar xfj "${NS3_ALLINONE_TARBALL}" \
    && rm -f "${NS3_ALLINONE_TARBALL}"

WORKDIR /home/ns3/ns-allinone-${NS3_VERSION}/ns-${NS3_VERSION}

# Build with Python bindings enabled
RUN ./ns3 configure --enable-python-bindings \
    && ./ns3 build

FROM ubuntu:22.04

ARG NS3_VERSION
ARG BUILD_DATE
ARG VCS_REF

ENV DEBIAN_FRONTEND=noninteractive

LABEL org.opencontainers.image.title="ns3-allinone-docker" \
    org.opencontainers.image.description="Container image with ns-allinone-${NS3_VERSION} and Python bindings enabled" \
    org.opencontainers.image.source="https://github.com/V2lsbGlhbVpoYW5n/ns3-allinone-docker" \
    org.opencontainers.image.licenses="MIT" \
    org.opencontainers.image.version="${NS3_VERSION}" \
    org.opencontainers.image.revision="${VCS_REF}" \
    org.opencontainers.image.created="${BUILD_DATE}"

# Slim runtime stage
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    g++ \
    python3 \
    && rm -rf /var/lib/apt/lists/*

RUN useradd -m -s /bin/bash ns3
USER ns3
WORKDIR /home/ns3
ENV PATH="/home/ns3/.local/bin:${PATH}"

# Keep python binding runtime and built ns-allinone tree
COPY --from=builder --chown=ns3:ns3 /home/ns3/.local /home/ns3/.local
COPY --from=builder --chown=ns3:ns3 /home/ns3/ns-allinone-${NS3_VERSION} /home/ns3/ns-allinone-${NS3_VERSION}

WORKDIR /home/ns3/ns-allinone-${NS3_VERSION}/ns-${NS3_VERSION}

# Default to an interactive shell in the ns-3.47 tree
CMD ["/bin/bash"]
