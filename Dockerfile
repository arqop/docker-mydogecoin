# syntax=docker/dockerfile:1
FROM ubuntu:24.04@sha256:261d8cb462e9e7dba34577fd5e443220b1d9cc650157958bbab4523a5c5124e2 AS build
ARG SOURCE_COMMIT=dc3582784a56145b231783624fce0eeb204f4234
ARG SOURCE_ARCHIVE_SHA256=dfc130429797b05194e1ae32cdcbdd3e50ff173cc6f9ca899d1673b71fa4d2ca
ARG MAKE_JOBS=2
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    autoconf automake bsdmainutils build-essential ca-certificates curl libboost-chrono-dev \
    libboost-filesystem-dev libboost-program-options-dev libboost-system-dev libboost-thread-dev \
    libdb5.3++-dev libdb5.3-dev libevent-dev libssl-dev libtool pkg-config \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /tmp
RUN curl --fail --show-error --location --retry 3 \
      "https://codeload.github.com/arqop/mydogecoin/tar.gz/${SOURCE_COMMIT}" -o source.tar.gz \
    && echo "${SOURCE_ARCHIVE_SHA256}  source.tar.gz" | sha256sum --check --strict \
    && mkdir source \
    && tar -xzf source.tar.gz -C source --strip-components=1
WORKDIR /tmp/source
RUN ./autogen.sh \
    && ./configure --without-gui --without-miniupnpc --disable-tests --disable-bench \
    && make -j"${MAKE_JOBS}" \
    && install -d /out/bin \
    && install -m 0755 src/mydogecoind /out/bin/mydogecoind \
    && install -m 0755 src/mydogecoin-cli /out/bin/mydogecoin-cli \
    && strip --strip-unneeded /out/bin/mydogecoind /out/bin/mydogecoin-cli

FROM ubuntu:24.04@sha256:261d8cb462e9e7dba34577fd5e443220b1d9cc650157958bbab4523a5c5124e2
ARG SOURCE_COMMIT=dc3582784a56145b231783624fce0eeb204f4234
ARG MYDOGECOIN_VERSION=1.14.2-arqop1
LABEL org.opencontainers.image.title="Mydogecoin Core" \
      org.opencontainers.image.source="https://github.com/arqop/docker-mydogecoin" \
      org.opencontainers.image.revision="${SOURCE_COMMIT}" \
      org.opencontainers.image.version="${MYDOGECOIN_VERSION}"
ENV HOME=/home/mydogecoin
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates coreutils curl libboost-chrono1.83.0 libboost-filesystem1.83.0 \
    libboost-program-options1.83.0 libboost-system1.83.0 libboost-thread1.83.0 \
    libdb5.3++t64 libevent-2.1-7t64 libevent-pthreads-2.1-7t64 libssl3t64 \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd --system --gid 10001 mydogecoin \
    && useradd --system --uid 10001 --gid 10001 --create-home --home-dir /home/mydogecoin \
       --shell /usr/sbin/nologin mydogecoin \
    && install -d -o 10001 -g 10001 /home/mydogecoin/.mydogecoin /usr/share/doc/mydogecoin
COPY --from=build /out/bin/mydogecoind /usr/local/bin/mydogecoind
COPY --from=build /out/bin/mydogecoin-cli /usr/local/bin/mydogecoin-cli
COPY --from=build /tmp/source/COPYING /usr/share/doc/mydogecoin/COPYING
RUN ldd /usr/local/bin/mydogecoind > /tmp/ldd && ! grep -F 'not found' /tmp/ldd && rm /tmp/ldd
WORKDIR /home/mydogecoin
USER 10001:10001
VOLUME ["/home/mydogecoin/.mydogecoin"]
EXPOSE 22777/tcp
HEALTHCHECK --interval=5m --timeout=10s --start-period=3m --retries=3 \
  CMD mydogecoin-cli -datadir=/home/mydogecoin/.mydogecoin -conf=/home/mydogecoin/.mydogecoin/mydogecoin.conf getblockcount >/dev/null || exit 1
ENTRYPOINT ["stdbuf", "-oL", "-eL", "mydogecoind"]
CMD ["-datadir=/home/mydogecoin/.mydogecoin", "-conf=/home/mydogecoin/.mydogecoin/mydogecoin.conf", "-printtoconsole"]
