
FROM ubuntu:24.04

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    gfortran \
    gcc \
    make \
    git \
    ca-certificates \
    libnetcdf-dev \
    libnetcdff-dev \
    netcdf-bin \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /workspace

CMD ["bash"]
