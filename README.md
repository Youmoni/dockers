# dockers

Youmoni's base images. The JDK 25 images are what every JVM service builds on:

| Image | Contents |
|---|---|
| `youmoni/jdk25-graalvm:<version>-shell` | GraalVM CE on Debian trixie with a shell. The services' `dockerBaseImage` |
| `youmoni/jdk25-graalvm:<version>` | The same JVM on a distroless base, no shell |
| `youmoni/jdk25-graalvm-docker-cli:<version>` | The shell image plus the Docker CLI |

`<version>` is the latest git tag without its `v`.

## Keeping the images current

- The base images are pinned by digest. Dependabot opens a PR when a digest moves.
- The shell and docker-cli images run `apt-get upgrade`. `PUSH=1 ./build.sh` rebuilds with `--pull --no-cache`, so a release always picks up the latest Debian fixes. A build without `PUSH=1` can reuse a cached layer.
- GraalVM is pinned by version and SHA-256 in the three Dockerfiles. The weekly `JDK 25 images` run fails when a newer GraalVM CE release exists. To bump it, change the version, the release tag, the archive version and both checksums, which are in the `.sha256` files next to the archives in the release.
- CI builds the three images and fails on a HIGH or CRITICAL finding that has a fix.

## Publishing

CI does not publish. After a change merges, tag it and publish all three images:

    git tag vX.Y.Z && git push origin vX.Y.Z && PUSH=1 ./build.sh

Then bump the tag in the services repo's `build.sbt` (`dockerBaseImage`). Nothing moves until that bump merges.
