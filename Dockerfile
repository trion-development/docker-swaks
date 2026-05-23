FROM alpine:3

ARG SWAKS_VERSION=20240103.0
LABEL swaks=$SWAKS_VERSION

RUN apk add -U --no-cache \
        perl \
        perl-net-ssleay \
        perl-io-socket-ssl \
        perl-net-dns \
        perl-digest-hmac \
        ca-certificates \
        sudo \
    && wget -qO- https://github.com/jetmore/swaks/releases/download/v${SWAKS_VERSION}/swaks-${SWAKS_VERSION}.tar.gz \
        | tar xz -C /tmp \
    && install -m 0755 /tmp/swaks-${SWAKS_VERSION}/swaks /usr/local/bin/swaks \
    && rm -rf /tmp/swaks-${SWAKS_VERSION}

RUN echo  '%wheel ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/wheel && \
adduser -u 1000 user -D && \
addgroup user wheel

USER 1000

ENTRYPOINT ["swaks"]
