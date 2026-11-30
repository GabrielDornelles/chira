# Chira on an NVIDIA GPU. The host only needs the driver, Docker and nvidia-container-toolkit.
FROM rust:1.95-bookworm AS build
WORKDIR /src
COPY Cargo.toml Cargo.lock ./
COPY src src
COPY static static
RUN cargo build --release --locked \
 && mkdir /out && cp target/release/chira /out/ \
 && cp -L target/release/libonnxruntime_providers_*.so /out/

# Ubuntu 22.04: same ffmpeg and glibc the app is developed on
FROM ubuntu:22.04
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates ffmpeg procps python3-pip \
 && rm -rf /var/lib/apt/lists/*
# CUDA 12, cuDNN 9 and TensorRT 10.9 libraries, from NVIDIA's pip wheels
RUN pip3 install --no-cache-dir \
    nvidia-cuda-runtime-cu12==12.9.79 \
    nvidia-cublas-cu12==12.9.1.4 \
    nvidia-cufft-cu12==11.4.1.4 \
    nvidia-cudnn-cu12==9.10.2.21 \
    tensorrt-cu12-libs==10.9.0.34
RUN printf '%s\n' /usr/local/lib/python3.10/dist-packages/nvidia/*/lib \
    /usr/local/lib/python3.10/dist-packages/tensorrt_libs > /etc/ld.so.conf.d/nvidia-wheels.conf && ldconfig
WORKDIR /app
COPY --from=build /out/ ./
COPY static static
ENV LD_LIBRARY_PATH=/app EP=trt \
    NVIDIA_VISIBLE_DEVICES=all NVIDIA_DRIVER_CAPABILITIES=compute,utility
# fail the build, not the first start, if a GPU library is missing
RUN ! ldd libonnxruntime_providers_*.so | grep 'not found'
CMD ["./chira"]
