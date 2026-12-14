#!/bin/sh
# Builds the images, tagged with the latest git tag without its "v" (v3.1.0 -> 3.1.0).
# JDK 25 images: multi-arch (linux/amd64, linux/arm64) with buildx, pushed only with PUSH=1, since a
# multi-arch image can't be loaded into the local daemon. The docker-cli image builds on the pushed
# shell image of the same version, so build with PUSH=1 to publish all three:
#   PUSH=1 ./build.sh

version=$(git describe --tags --abbrev=0 --always)
version=${version#v}
builder=${BUILDER:-multiarch}
push=""
fresh=""
[ "$PUSH" = "1" ] && push="--push" && fresh="--pull --no-cache" # a release re-runs apt-get upgrade on a fresh base

jdk25() { # <tag> <directory> [build args...]
  tag=$1
  dir=$2
  shift 2
  echo "--------------------------------------------------------------------"
  echo "Building youmoni/$tag from $dir"
  docker buildx build --builder "$builder" --platform linux/amd64,linux/arm64 \
    -t "youmoni/$tag" $push $fresh "$@" "$dir" || exit 1
}

jdk25 "jdk25-graalvm:$version-shell" jdk25/jdk25-graalvm-shell
jdk25 "jdk25-graalvm:$version" jdk25/jdk25-graalvm
jdk25 "jdk25-graalvm-docker-cli:$version" jdk25/jdk25-graalvm-docker-cli \
  --build-arg "BASE_VERSION=$version"

echo "--------------------------------------------------------------------"
echo "Building older images"
echo "--------------------------------------------------------------------"

for d in $(find . -name Dockerfile -not -path "./jdk25/*" -exec dirname {} \;); do
  if [ -d $d ]; then
    echo "--------------------------------------------------------------------"
    echo "Building $d"
    image=$(basename $d)
    tag="youmoni/$image:$version"
    (cd $d; docker build -t $tag .)
  fi
done
