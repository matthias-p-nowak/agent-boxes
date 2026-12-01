
FROM debian:trixie-slim

ENV TZ=Europe/Oslo
ENV DEBIAN_FRONTEND=noninteractive

ADD dev /tmp/dev

# Host user/group IDs for the dev user; supplied by compose.yaml build args.
ARG PI_UID=1000
ARG PI_GID=1000

RUN PI_UID="${PI_UID}" PI_GID="${PI_GID}" sh /tmp/dev/install-root.sh

ENV PATH="/home/dev/.local/bin:/home/dev/bin:/usr/local/go/bin:${PATH}"

USER dev
ENV HOME=/home/dev

RUN sh /tmp/dev/install-dev.sh

WORKDIR /workspace
ENTRYPOINT ["bash"]
