# Base image
FROM ubuntu:resolute-20260108

ENV DEBIAN_FRONTEND=noninteractive

# Update + cài package + Node.js 22 (OpenClaw CLI)
RUN apt-get update && \
    apt-get install -y \
        ca-certificates \
        curl \
        git \
        net-tools \
        nano \
        openssh-server \
        psmisc && \
    curl -fsSL https://deb.nodesource.com/setup_22.x | bash - && \
    apt-get install -y nodejs && \
    npm install -g openclaw@latest && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Tạo thư mục cần thiết cho ssh
RUN mkdir -p /var/run/sshd

# Set password cho root (đổi lại nếu cần)
RUN echo 'root:root@123' | chpasswd

# Cho phép root login & password auth
RUN sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/' /etc/ssh/sshd_config && \
    sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config

RUN git clone https://github.com/google-gemini/gemini-cli /opt/gemini-cli \
    && cd /opt/gemini-cli \
    && npm install \
    && npm link

COPY docker-entrypoint.sh /docker-entrypoint.sh
RUN chmod +x /docker-entrypoint.sh

# Expose 2 ports
EXPOSE 8085

RUN sed -i 's/\r$//' /docker-entrypoint.sh && \
    chmod +x /docker-entrypoint.sh
    
ENTRYPOINT ["/docker-entrypoint.sh"]
