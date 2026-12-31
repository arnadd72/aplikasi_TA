"""Hitung skor acuan model untuk foto uji, di luar Flutter.

Pakai: python tool/skor_acuan.py <model.tflite> <folder test_928> <folder DLL TFLite> <keluaran.json>
Folder DLL: %LOCALAPPDATA%/Pub/Cache/hosted/pub.dev/flutter_litert-4.5.0/windows
Praproses sama dengan pelatihan: RGB, 224 x 224, dibagi 255.
"""
import ctypes as c
import json
import os
import site
import sys

sys.path.append(site.getusersitepackages())
import numpy as np
from PIL import Image

model, folder, dll, keluar = map(os.path.abspath, sys.argv[1:5])
LABEL = ["brown_spot", "leaf_blast", "leaf_blight", "normal"]

os.add_dll_directory(dll)
t = c.CDLL(os.path.join(dll, "libtensorflowlite_c-win.dll"))
P = c.c_void_p
for nama, hasil, arg in [
    ("TfLiteModelCreateFromFile", P, [c.c_char_p]),
    ("TfLiteInterpreterCreate", P, [P, P]),
    ("TfLiteInterpreterAllocateTensors", c.c_int, [P]),
    ("TfLiteInterpreterGetInputTensor", P, [P, c.c_int32]),
    ("TfLiteInterpreterGetOutputTensor", P, [P, c.c_int32]),
    ("TfLiteTensorCopyFromBuffer", c.c_int, [P, P, c.c_size_t]),
    ("TfLiteTensorCopyToBuffer", c.c_int, [P, P, c.c_size_t]),
    ("TfLiteInterpreterInvoke", c.c_int, [P]),
]:
    f = getattr(t, nama)
    f.restype, f.argtypes = hasil, arg

m = t.TfLiteModelCreateFromFile(model.encode())
i = t.TfLiteInterpreterCreate(m, None)
assert m and i and t.TfLiteInterpreterAllocateTensors(i) == 0
masuk, luar = t.TfLiteInterpreterGetInputTensor(i, 0), t.TfLiteInterpreterGetOutputTensor(i, 0)

hasil, benar = [], 0
for k, label in enumerate(LABEL):
    for nama in sorted(os.listdir(os.path.join(folder, label))):
        g = Image.open(os.path.join(folder, label, nama)).convert("RGB")
        if g.size != (224, 224):
            g = g.resize((224, 224), Image.BILINEAR)
        x = np.asarray(g, dtype=np.float32) / 255
        y = np.zeros(4, dtype=np.float32)
        assert t.TfLiteTensorCopyFromBuffer(masuk, x.ctypes.data, x.nbytes) == 0
        assert t.TfLiteInterpreterInvoke(i) == 0
        assert t.TfLiteTensorCopyToBuffer(luar, y.ctypes.data, y.nbytes) == 0
        benar += int(y.argmax()) == k
        hasil.append({"berkas": f"{label}/{nama}", "label": k, "skor": [float(v) for v in y]})

with open(keluar, "w", encoding="utf8") as f:
    json.dump(hasil, f)
print(f"{benar}/{len(hasil)} benar")
