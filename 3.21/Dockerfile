# syntax=docker/dockerfile:1

#======================================================================================================================
# STAGE 0: store build information
#======================================================================================================================

FROM --platform=${BUILDPLATFORM} quay.io/bfren-bin/alpine:3.21.10 AS build
ARG TARGETPLATFORM

RUN \
    # save platform and version information to log
    echo "Platform: ${TARGETPLATFORM}" >> /log && \
    echo "Alpine: 3.21.10" >> /log && \
    echo "Busybox: 1.37.0" >> /log && \
    echo "Nushell: 0.117.0" >> /log


#======================================================================================================================
# STAGE 1: load busybox
#======================================================================================================================

FROM quay.io/bfren-bin/busybox:1.37.0-261205 AS busybox


#======================================================================================================================
# STAGE 2: load nushell
#======================================================================================================================

FROM quay.io/bfren-bin/nushell:0.117.0-alpine-261205 AS nushell


#======================================================================================================================
# STAGE 3: load figlet
#======================================================================================================================

FROM quay.io/bfren-bin/figlet:2.2.5-261205 AS figlet


#======================================================================================================================
# STAGE 4: install bfren platform
#======================================================================================================================

FROM quay.io/bfren-bin/alpine:3.21.10 AS install

ARG BF_IMAGE
ARG BF_PUBLISHING
ARG BF_VERSION

ENV \
    # path to bf configuration - installation script requires this
    BF_ETC=/etc/bf \
    # set container to this timezone
    BF_TZ=Europe/London \
    # whether or not to upgrade packages during installation
    #   0: no
    #   1: yes
    BF_UPGRADE_PACKAGES=1 \
    # Nushell version string to check against installed verion after installation
    NU_VERSION=0.117.0

RUN \
    # upgrade packages before bfren BusyBox is copied in, in case Alpine's busybox package is upgraded - which would
    # replace /bin/busybox with Alpine's build, which has no envdir
    # Nushell is not installed yet, so this uses apk directly rather than 'bf pkg upgrade'
    if [ "${BF_UPGRADE_PACKAGES}" = "1" ] ; then \
        apk upgrade --no-cache ; \
    fi

COPY --from=build /log /etc/bf/BUILD
COPY --from=busybox / /bin
COPY --from=nushell / /
COPY --from=figlet / /

RUN \
    # install busybox applets as symlinks - unlike hard links they cannot be split from /bin/busybox when layers are
    # copied or cached
    busybox --install -s

# tests are copied with everything else so bf-install removes them from published images
COPY ./overlay /
COPY ./3.21/overlay /

RUN \
    # setup Nushell using preinstallation script
    chmod +x /preinstall && /preinstall && \
    # ca-certificates is required but we don't want Debian to install it
    apk add --no-cache ca-certificates && \
    # run standard bf installation executable
    chmod +x /usr/bin/bf/bf-install && /usr/bin/bf/bf-install


#======================================================================================================================
# STAGE 5: create final image
#======================================================================================================================

FROM scratch AS final
COPY --from=install / /

LABEL org.opencontainers.image.description="Alpine Linux with Nushell."
LABEL org.opencontainers.image.source="https://github.com/bfren/docker-alpine"

ENV \
    # debug log output
    #   0: disable
    #   1: enable
    BF_DEBUG=0 \
    # path to bfren configuration directory
    BF_ETC=/etc/bf \
    # add bfren executables to PATH
    PATH=/usr/bin/bf:${PATH}

ENTRYPOINT [ "/init" ]
