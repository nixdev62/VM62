FROM alpine:3.19

# Install base packages: browser, X server, WM, VNC, supervisor, curl
RUN apk add --no-cache \
    chromium \
    xvfb \
    openbox \
    x11vnc \
    supervisor \
    curl \
    bash \
    ca-certificates

# Install sing-box (userspace WireGuard client)
RUN SINGBOX_VERSION=1.8.7 && \
    curl -L -o /tmp/sing-box.tar.gz https://github.com/SagerNet/sing-box/releases/download/v${SINGBOX_VERSION}/sing-box-${SINGBOX_VERSION}-linux-amd64.tar.gz && \
    tar -xzf /tmp/sing-box.tar.gz -C /usr/local/bin --strip-components=1 && \
    rm /tmp/sing-box.tar.gz && \
    chmod +x /usr/local/bin/sing-box

# Install noVNC from GitHub and provide a stable launcher
RUN curl -L https://github.com/novnc/noVNC/archive/refs/heads/master.tar.gz \
    | tar -xz -C /opt && \
    ln -s /opt/noVNC-master/utils/launch.sh /usr/local/bin/novnc-launch

# Create working dirs (fixes supervisord log error)
RUN mkdir -p /etc/sing-box /var/log/supervisor

# Copy configs
COPY supervisord.conf /etc/supervisord.conf
COPY sing-box.json /etc/sing-box/config.json

# Environment
ENV DISPLAY=:0
ENV LANG=en_US.UTF-8
ENV LC_ALL=en_US.UTF-8

# Expose noVNC HTTP port
EXPOSE 8080

# Start everything via supervisord
CMD ["/usr/bin/supervisord", "-c", "/etc/supervisord.conf"]
