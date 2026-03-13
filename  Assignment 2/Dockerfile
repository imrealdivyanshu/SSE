FROM ubuntu:22.04
ENV DEBIAN_FRONTEND=noninteractive

RUN dpkg --add-architecture i386 \
 && apt-get update \
 && apt-get install -y --no-install-recommends \
    build-essential gcc-multilib g++-multilib \
    libc6-dev-i386 \
    python3 python3-pip \
    gdb binutils file vim nano \
    git curl wget \
 && apt-get clean \
 && rm -rf /var/lib/apt/lists/*

RUN pip3 install --no-cache-dir pwntools
RUN pip3 install ropper

WORKDIR /work
ENV HOME=/work

COPY . /work

RUN mkdir -p /root \
 && cp /work/gef.py /root/.gdbinit-gef.py \
 && echo "source /root/.gdbinit-gef.py" >> /root/.gdbinit

CMD ["/bin/bash"]
