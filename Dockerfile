# ns-3 network simulator in a portable container
#
# The same Dockerfile works for ARM (Apple Silicon) and Intel/AMD (x86-64):
# Docker builds for the chip of the machine it runs on.
#
# Build on an ARM Mac:        docker build -t lponce28/ns3:3.49-arm64 .
# Build on an Intel/AMD VM:   docker build -t lponce28/ns3:3.49-amd64 .
# Other ns-3 version:         add --build-arg NS3_VERSION=3.48
#
# Needs entrypoint.sh in the same folder. 

FROM ubuntu:24.04

ARG NS3_VERSION=3.49
ENV DEBIAN_FRONTEND=noninteractive

# Build tools and common optional dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential cmake ninja-build python3 git ca-certificates \
        curl bzip2 libxml2-dev libsqlite3-dev pkg-config \
    && rm -rf /var/lib/apt/lists/*

#Download the release from the official ns-3 Git repository (tag "ns-<version>")
RUN git clone --depth 1 --branch ns-${NS3_VERSION} \
        https://gitlab.com/nsnam/ns-3-dev.git /ns3

#Configure and build (this is the slow step, done once at image build time)
WORKDIR /ns3
RUN ./ns3 configure --enable-examples --enable-tests \
    && ./ns3 build

#Your simulation files get mounted here
VOLUME /sims

COPY entrypoint.sh /usr/local/bin/ns3-entry
#Strip Windows line endings in case the file was saved on Windows
RUN sed -i 's/\r$//' /usr/local/bin/ns3-entry && chmod +x /usr/local/bin/ns3-entry

ENTRYPOINT ["ns3-entry"]
CMD ["shell"]
