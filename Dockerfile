FROM kalilinux/kali-rolling

# Pre-install the tools used in this lab so the attacker box is ready to go.
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        sqlmap \
        nuclei \
        hashcat \
        john \
        curl \
        iputils-ping \
        ca-certificates && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /root
