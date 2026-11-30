# One-off job: downloads the YOLO26 weights and exports them to ONNX. Runs on the CPU.
FROM python:3.12-slim-bookworm
RUN apt-get update \
 && apt-get install -y --no-install-recommends libgl1 libglib2.0-0 \
 && rm -rf /var/lib/apt/lists/*
RUN pip install --no-cache-dir torch==2.7.1 torchvision==0.22.1 --index-url https://download.pytorch.org/whl/cpu \
 && pip install --no-cache-dir ultralytics==8.4.202 onnx
COPY research/export_ultra_wrapped.py docker/export_models.sh /opt/
WORKDIR /tmp
CMD ["sh", "/opt/export_models.sh"]
