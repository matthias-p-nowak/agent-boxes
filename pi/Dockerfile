
FROM fedora:latest

ENV TZ=Europe/Oslo


ARG PI_UID=1000
ARG PI_GID=1000

RUN dnf install -y --setopt=install_weak_deps=False sudo shadow-utils \
    tmux \
    procps-ng \
    curl \
    ca-certificates \
    wget \
    git \
  && dnf clean all \
  && groupadd --gid "${PI_GID}" dev \
  && useradd --uid "${PI_UID}" --gid "${PI_GID}" --create-home --shell /bin/bash dev \
  && echo "done base install"

ADD dev /tmp/dev
RUN cp /tmp/dev/sudoers-dev /etc/sudoers.d/dev \
  && chmod 440 /etc/sudoers.d/dev \
  && chmod +x /tmp/dev/*.sh \
  && echo "scripts added"

ENV PATH="/home/dev/.local/bin:/home/dev/bin:/usr/local/go/bin:${PATH}"
ENV NPM_CONFIG_CACHE=/cache/npm-dev

USER dev
ENV HOME=/home/dev

WORKDIR /workspace
ENTRYPOINT ["/tmp/dev/install-dev.sh"]
