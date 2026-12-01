FROM ubuntu:26.04

ENV DEBIAN_FRONTEND=noninteractive
ENV BROWSER=/usr/bin/google-chrome-stable
ENV CHROME_PATH=/usr/bin/google-chrome-stable

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl git openssh-client xdg-utils fonts-liberation \
    dbus libgtk-3-0t64 libnss3 libasound2t64 libgbm1 libdrm2 libxkbcommon0 \
    libatk1.0-0t64 libatk-bridge2.0-0t64 libcups2t64 libsecret-1-0 libnotify4 \
    libxss1 libxtst6 libx11-xcb1 libxcomposite1 libxdamage1 libxrandr2 \
    libxfixes3 libxshmfence1 libpango-1.0-0 libcairo2 libegl1 libgl1 \
    libgl1-mesa-dri mesa-vulkan-drivers libwayland-client0 \
    libxkbfile1 libatspi2.0-0 fonts-noto-color-emoji \
    && rm -rf /var/lib/apt/lists/*

# non-root user matching host UID/GID
ARG HOST_UID=1000
ARG HOST_GID=1000
RUN (userdel -r ubuntu 2>/dev/null || true) \
    && groupadd -g ${HOST_GID} dev \
    && useradd -m -u ${HOST_UID} -g ${HOST_GID} -s /bin/bash dev

# ANTIGRAVITY
COPY downloads/antigravity.tar.gz /tmp/antigravity.tar.gz
RUN mkdir -p /opt/antigravity \
    && tar xzf /tmp/antigravity.tar.gz -C /opt/antigravity --strip-components=1 \
    && rm /tmp/antigravity.tar.gz

COPY scripts/start-antigravity.sh /usr/local/bin/start-antigravity.sh
RUN chmod +x /usr/local/bin/start-antigravity.sh

# CHROME for the browser subagent
RUN curl -fsSL https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb -o /tmp/chrome.deb \
    && apt-get update \
    && apt-get install -y --no-install-recommends /tmp/chrome.deb \
    && rm -rf /tmp/chrome.deb /var/lib/apt/lists/* \
    && mv /opt/google/chrome/google-chrome /opt/google/chrome/google-chrome.orig \
    && printf '#!/bin/sh\nexec /opt/google/chrome/chrome --no-sandbox --ozone-platform=wayland "$@"\n' > /opt/google/chrome/google-chrome \
    && chmod +x /opt/google/chrome/google-chrome

# NPM and NODE.JS and PYTHON
RUN apt-get update \
    && apt-get install -y --no-install-recommends nodejs npm \
    python3 \
    && rm -rf /var/lib/apt/lists/*
    
USER dev
WORKDIR /workspace
ENTRYPOINT ["/usr/local/bin/start-antigravity.sh"]
