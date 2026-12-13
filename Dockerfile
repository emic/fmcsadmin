FROM --platform=linux/x86_64 ubuntu:24.04@sha256:b7521181b30c566b297c6b60a0a59124213353c05552c67c76285ffef2866486

RUN apt update && apt install -y curl tar make bash git build-essential

# Install Go 1.27
WORKDIR /root

RUN echo "625e6b3f7170876645a980a9c5813c1bba8b3182ba2d06f002b8dcbb599b9f1f go1.26.12.linux-amd64.tar.gz" > SHA256SUMS && curl -LO https://go.dev/dl/go1.26.12.linux-amd64.tar.gz && sha256sum -c SHA256SUMS && tar -C /tmp -xzf go1.26.12.linux-amd64.tar.gz && rm -f /root/go1.26.12.linux-amd64.tar.gz && mv /tmp/go go1.26

WORKDIR /root/go/src/go.googlesource.com/go

RUN git clone https://go.googlesource.com/go goroot && cd goroot && git checkout f5502b774a978526436e7e00b1ddcdd37467d183 && cd src && export GOROOT_BOOTSTRAP=/root/go1.26 && ./all.bash

RUN cp -pr /root/go/src/go.googlesource.com/go/goroot /usr/local/go

RUN /usr/local/go/bin/go version

# Install Goss 0.4.10
WORKDIR /root/go/src/github.com/goss-org

ARG GOSS_COMMIT_HASH="3ff92c1224f06c3ee08a17bd58f03948d798b392"

RUN curl -L https://github.com/goss-org/goss/archive/${GOSS_COMMIT_HASH}.tar.gz | tar -xzvf -

RUN mv "goss-${GOSS_COMMIT_HASH}" goss && cd goss && PATH=$PATH:/usr/local/go/bin TRAVIS_TAG=0.4.10 make build
