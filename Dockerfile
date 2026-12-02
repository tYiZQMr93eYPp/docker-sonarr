# syntax=docker/dockerfile:1

FROM ghcr.io/linuxserver/baseimage-alpine:3.24

# set version label
ARG BUILD_DATE
ARG VERSION
ARG SONARR_BRANCH=main
LABEL build_version="Version:- ${VERSION} Build-date:- ${BUILD_DATE}"
LABEL maintainer="tYiZQMr93eYPp"

# set environment variables
ENV XDG_CONFIG_HOME="/config/xdg" \
  SONARR_BRANCH=${SONARR_BRANCH} \
  COMPlus_EnableDiagnostics=0 \
  PGGSSENCMODE=disable \
  TMPDIR=/run/sonarr-temp

# Sonarr is built from source by .github/workflows/build.yml into ./sonarr
COPY sonarr/ /app/sonarr/bin/

RUN \
  echo "**** install packages ****" && \
  apk add --no-cache \
    icu-libs \
    krb5-libs \
    sqlite-libs \
    xmlstarlet && \
  echo "**** configure sonarr ****" && \
  printf 'UpdateMethod=docker\nBranch=%s\nPackageVersion=%s\nPackageAuthor=[tYiZQMr93eYPp](https://github.com/tYiZQMr93eYPp/docker-sonarr)\n' "${SONARR_BRANCH}" "${VERSION:-LocalBuild}" > /app/sonarr/package_info && \
  printf "Version: ${VERSION}\nBuild-date: ${BUILD_DATE}" > /build_version && \
  echo "**** cleanup ****" && \
  rm -rf \
    /app/sonarr/bin/Sonarr.Update \
    /tmp/*

# add local files
COPY root/ /

# ports and volumes
EXPOSE 8989

VOLUME /config
