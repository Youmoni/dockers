# The shell image of the same release; build.sh passes its version.
ARG BASE_VERSION=3.1.0
FROM youmoni/jdk25-graalvm:${BASE_VERSION}-shell
LABEL maintainer="https://www.youmoni.com"
ARG BASE_DEBIAN_DISTRO="trixie"
RUN apt-get update && apt-get upgrade -y && apt-get install -y --no-install-recommends \
		curl \
		ca-certificates \
	&& rm -rf /var/lib/apt/lists/*
ADD --chmod=0644 --checksum=sha256:1500c1f56fa9e26b9b8f42452a553675796ade0807cdce11975eb98170b3a570 \
	https://download.docker.com/linux/debian/gpg /etc/apt/keyrings/docker.asc
ADD <<-EOT /etc/apt/sources.list.d/docker.sources
Types: deb
URIs: https://download.docker.com/linux/debian
Suites: ${BASE_DEBIAN_DISTRO}
Components: stable
Signed-By: /etc/apt/keyrings/docker.asc
EOT
RUN apt-get update && apt-get install -y --no-install-recommends \
		docker-ce-cli \
	&& rm -rf /var/lib/apt/lists/*