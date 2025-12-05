FROM ubuntu:24.04 AS base

ARG FASTSDCPU_VERSION=6b85c54accb39213c96ac3f061515d8c0bb36eed

RUN apt update && apt-get install -y python3 python3-venv python3-wheel ffmpeg git wget build-essential

RUN git clone https://github.com/rupeshs/fastsdcpu /app \
    && cd app \
    && git checkout -b $FASTSDCPU_VERSION

WORKDIR /app

SHELL ["/bin/bash", "-c"]

ADD https://astral.sh/uv/install.sh /uv-installer.sh
RUN sh /uv-installer.sh && rm /uv-installer.sh
ENV PATH="/root/.local/bin/:$PATH"


RUN echo y | bash -x ./install.sh --disable-gui

# GGUF Flux models support
# https://github.com/rupeshs/fastsdcpu?tab=readme-ov-file#build-stablediffusioncpp-shared-library-for-gguf-flux-model-supportoptional
RUN apt update && apt install -y cmake
RUN cd / \
    && git clone https://github.com/leejet/stable-diffusion.cpp stable-diffusion \
    && cd stable-diffusion \
    && git pull origin master \
    && git checkout 14206fd48832ab600d9db75f15acb5062ae2c296 \
    && git submodule init \
    && git submodule update \
    && cmake . -DSD_BUILD_SHARED_LIBS=ON \
    && cmake --build . --config Release \
    && cp bin/libstable-diffusion.so /app/libstable-diffusion.so

VOLUME /app/lora_models
VOLUME /app/controlnet_models
VOLUME /root/.cache/huggingface

ENV GRADIO_SERVER_NAME=0.0.0.0

ENTRYPOINT ["/bin/bash"]


FROM base AS webui

EXPOSE 7860

CMD ["/app/start-webui.sh"]


FROM base AS api

EXPOSE 8000

CMD ["/app/start-webserver.sh"]
