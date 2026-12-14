# Vendored from https://github.com/SoftInstigate/graalvm-docker (Apache-2.0), modified by Youmoni:
# GraalVM version and checksum args, the checksum check, labels. Their published images lag GraalVM releases.
# Distroless GraalVM Docker Image
# No shell, no package manager, no login capability
# Multi-arch: linux/amd64, linux/arm64
# Maximum security - only runtime dependencies
# Expected size: ~285MB

# Global, so the final stage's labels see it too
ARG GRAALVM_VERSION=25.6.5.1

FROM debian:trixie-slim@sha256:8aa5a7bf5a1955bddbe7d74fcdd0b91ab30e74362a8b73af672b0481b35b44a0 AS downloader

ARG GRAALVM_RELEASE_TAG=graal-25.6.5.1
ARG GRAALVM_ARCHIVE_VERSION=25i6-25.0.5.1
# SHA-256 of each archive, from the .sha256 files next to them in the release: bump with the version.
ARG GRAALVM_SHA256_AMD64=d792848db26f1602f0a5cf2cd9279d9a652d32ab450d891ce616c9ca67e359d0
ARG GRAALVM_SHA256_ARM64=d8e6edf0009bb5d70c6a670eb030d36aa804795427306434c0f7f63c01435307
ARG TARGETARCH

WORKDIR /tmp

# Map Docker's TARGETARCH to GraalVM's architecture naming and the archive's checksum
RUN case "${TARGETARCH}" in \
      amd64) echo "linux-x64 ${GRAALVM_SHA256_AMD64}" > /tmp/graalvm_arch ;; \
      arm64) echo "linux-aarch64 ${GRAALVM_SHA256_ARM64}" > /tmp/graalvm_arch ;; \
      *) echo "Unsupported architecture: ${TARGETARCH}" && exit 1 ;; \
    esac

RUN apt-get update \
  && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
  && rm -rf /var/lib/apt/lists/*

# Download GraalVM, verify it against the pinned checksum, extract it
RUN read GRAALVM_ARCH GRAALVM_SHA256 < /tmp/graalvm_arch \
  && curl -fsSL "https://github.com/graalvm/graalvm-ce-builds/releases/download/${GRAALVM_RELEASE_TAG}/graalvm-community-jdk-${GRAALVM_ARCHIVE_VERSION}_${GRAALVM_ARCH}_bin.tar.gz" \
    -o graalvm.tar.gz \
  && echo "${GRAALVM_SHA256}  graalvm.tar.gz" | sha256sum -c - \
  && mkdir -p /opt/graalvm \
  && tar -xzf graalvm.tar.gz -C /opt/graalvm --strip-components=1 \
  && rm graalvm.tar.gz

# Aggressive cleanup - remove everything not needed for runtime
# Remove GUI libraries since RESTHeart is a server application
RUN cd /opt/graalvm \
  && rm -rf \
    lib/src.zip \
    lib/visualvm \
    lib/static \
    lib/svm \
    jmods \
    man \
    demo \
    sample \
    include \
  && cd lib \
  && rm -rf \
    libjavafx*.so \
    libprism*.so \
    libglass*.so \
    libfx*.so \
    libjfx*.so \
    libgstreamer*.so \
    libsplashscreen.so \
    libnative-image*.so \
    ct.sym \
  && cd /opt/graalvm \
  && find . -name "*.diz" -delete \
  && find . -name "*.debuginfo" -delete

# Build minimal runtime deps layer
FROM debian:trixie-slim@sha256:8aa5a7bf5a1955bddbe7d74fcdd0b91ab30e74362a8b73af672b0481b35b44a0 AS runtime-deps

ARG TARGETARCH

RUN apt-get update \
  && apt-get install -y --no-install-recommends \
    zlib1g \
  && rm -rf /var/lib/apt/lists/*

# Copy libs to a common location based on architecture
RUN mkdir -p /staging/lib && \
    case "${TARGETARCH}" in \
      amd64) cp -P /lib/x86_64-linux-gnu/libz.so* /staging/lib/ || \
             cp -P /usr/lib/x86_64-linux-gnu/libz.so* /staging/lib/ ;; \
      arm64) cp -P /lib/aarch64-linux-gnu/libz.so* /staging/lib/ || \
             cp -P /usr/lib/aarch64-linux-gnu/libz.so* /staging/lib/ ;; \
    esac

# Use Google's distroless base - no shell, no package manager
FROM gcr.io/distroless/base-debian13:nonroot@sha256:90ec1ffea069bc956aefca8e868eaf22db7126950e25fc63913c07a5c518ec75

LABEL maintainer="https://www.youmoni.com"
LABEL description="Distroless GraalVM image with no shell - maximum security"
ARG GRAALVM_VERSION
LABEL org.opencontainers.image.version="${GRAALVM_VERSION}"
LABEL org.opencontainers.image.source="https://github.com/Youmoni/dockers"

# Copy required runtime libraries
COPY --from=runtime-deps /staging/lib/* /lib/

# Copy only the JVM from builder
COPY --from=downloader /opt/graalvm /opt/graalvm

# Copy CA certificates for HTTPS
COPY --from=downloader /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/

ENV JAVA_HOME=/opt/graalvm
ENV PATH=/opt/graalvm/bin
ENV LANG=en_US.UTF-8
ENV JAVA_OPTS="-Djava.awt.headless=true"

WORKDIR /opt/app

# No shell available - direct Java execution only
ENTRYPOINT ["/opt/graalvm/bin/java"]
