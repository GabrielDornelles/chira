#!/bin/sh
# Creates whatever is missing in /models. MODELS="s m" and SIZES="544x960 ..." narrow or widen the set.
set -e
for m in ${MODELS:-s m}; do
  for size in ${SIZES:-544x960 736x1280 1088x1920}; do
    out="/models/yolo26${m}_${size}.onnx"
    [ -s "$out" ] && { echo "have $out"; continue; }
    echo "exporting $out ..."
    # export to a temporary name, so an interrupted run never leaves a broken model behind
    python /opt/export_ultra_wrapped.py "yolo26${m}.pt" /tmp/model.onnx --imgsz "${size%x*}" "${size#*x}"
    cp /tmp/model.onnx "$out.part"
    mv "$out.part" "$out"
  done
done
echo "models ready"
