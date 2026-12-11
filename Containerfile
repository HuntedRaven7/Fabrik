# syntax=docker/dockerfile:1.7
ARG BASE_IMAGE=ghcr.io/huntedraven7/workstation:base
FROM ${BASE_IMAGE} AS base
ARG CHANNEL=stable
ENV CHANNEL=${CHANNEL}

COPY build_files /build
COPY system_files /
COPY flatpak /flatpak

RUN chmod +x /build/*.sh && \
    /build/00-setup.sh && \
    /build/01-packages.sh && \
    /build/02-sysconfig.sh && \
    /build/03-finalize.sh

LABEL containers.bootc=1 \
      ostree.bootable=1

RUN bootc container lint
