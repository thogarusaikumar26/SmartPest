import os
import json
import torch
import numpy as np
import torch.nn.functional as F
from torchvision import transforms
from torchvision.models import (
    convnext_small, swin_t, efficientnet_b5,
    ConvNeXt_Small_Weights, Swin_T_Weights, EfficientNet_B5_Weights
)
from PIL import Image
from ultralytics import YOLO
import xgboost as xgb

DEVICE = torch.device("cuda" if torch.cuda.is_available() else "cpu")

BASE_DIR = r"D:\projects\major\smartpest_backend"
CLASS_FILE = os.path.join(BASE_DIR, "classes.txt")

MODEL_DIR = os.path.join(BASE_DIR, "models")
YOLO_MODEL = os.path.join(MODEL_DIR, "best.pt")

with open(CLASS_FILE, "r", encoding="utf-8") as f:
    CLASS_NAMES = [line.strip() for line in f if line.strip()]

NUM_CLASSES = len(CLASS_NAMES)

yolo = YOLO(YOLO_MODEL)

def load_model(model, ckpt_path, key="model_state"):
    ckpt = torch.load(ckpt_path, map_location=DEVICE)
    if isinstance(ckpt, dict) and key in ckpt:
        ckpt = ckpt[key]
    model.load_state_dict(ckpt, strict=False)
    model.to(DEVICE).eval()
    return model


conv = convnext_small(weights=ConvNeXt_Small_Weights.IMAGENET1K_V1)
conv.classifier[2] = torch.nn.Linear(conv.classifier[2].in_features, NUM_CLASSES)
conv = load_model(conv, os.path.join(MODEL_DIR, "convnext_best.pth"))

swin = swin_t(weights=Swin_T_Weights.IMAGENET1K_V1)
swin.head = torch.nn.Linear(swin.head.in_features, NUM_CLASSES)
swin = load_model(swin, os.path.join(MODEL_DIR, "swin_tiny_best.pth"))

eff = efficientnet_b5(weights=EfficientNet_B5_Weights.IMAGENET1K_V1)
eff.classifier[1] = torch.nn.Linear(eff.classifier[1].in_features, NUM_CLASSES)
eff = load_model(eff, os.path.join(MODEL_DIR, "efficientnet_b5_best.pth"))

from resnest.torch import resnest50

resnest = resnest50(pretrained=False)
resnest.fc = torch.nn.Linear(resnest.fc.in_features, NUM_CLASSES)
resnest = load_model(resnest, os.path.join(MODEL_DIR, "resnest_best.pth"))

meta_model = xgb.Booster()
meta_model.load_model(os.path.join(MODEL_DIR, "xgboost_meta_model.json"))

transform_384 = transforms.Compose([
    transforms.Resize((384, 384)),
    transforms.ToTensor(),
    transforms.Normalize([0.485, 0.456, 0.406],
                         [0.229, 0.224, 0.225])
])

transform_380 = transforms.Compose([
    transforms.Resize((380, 380)),
    transforms.ToTensor(),
    transforms.Normalize([0.485, 0.456, 0.406],
                         [0.229, 0.224, 0.225])
])


@torch.inference_mode()
def predict_from_path(image_path: str):

    img = Image.open(image_path).convert("RGB")

    yolo_results = yolo(image_path)
    result = yolo_results[0]

    annotated_path = image_path.replace(".jpg", "_annotated.jpg")
    result.save(filename=annotated_path)

    if len(result.boxes) == 0:
        return {
            "pest_name": "Not a pest",
            "confidence": 0.0,
            "annotated_image": annotated_path
        }

    boxes = result.boxes
    confs = boxes.conf.cpu().numpy()
    best_idx = np.argmax(confs)
    best_box = boxes.xyxy[best_idx].cpu().numpy().astype(int)

    x1, y1, x2, y2 = best_box

    x1 = max(0, x1)
    y1 = max(0, y1)
    x2 = min(img.width, x2)
    y2 = min(img.height, y2)

    crop = img.crop((x1, y1, x2, y2))

    x_384 = transform_384(crop).unsqueeze(0).to(DEVICE)
    x_380 = transform_380(crop).unsqueeze(0).to(DEVICE)

    p1 = F.softmax(conv(x_384), dim=1)
    p2 = F.softmax(swin(x_384), dim=1)
    p3 = F.softmax(eff(x_380), dim=1)
    p4 = F.softmax(resnest(x_384), dim=1)

    p1 = p1.cpu().numpy()
    p2 = p2.cpu().numpy()
    p3 = p3.cpu().numpy()
    p4 = p4.cpu().numpy()

    # meta_input = np.hstack([p1, p2, p3, p4])
    # dmatrix = xgb.DMatrix(meta_input)

    # meta_probs = meta_model.predict(dmatrix)
    # meta_probs = np.array(meta_probs)

    # if meta_probs.ndim == 1:
    #     meta_probs = np.vstack([1 - meta_probs, meta_probs]).T

    # idx = np.argmax(meta_probs)
    # conf = float(meta_probs[0][idx])
    # pest_name = CLASS_NAMES[idx]

    all_probs = np.stack([p1, p2, p3, p4], axis=0) 

    max_probs = np.max(all_probs, axis=0)   

    idx = int(np.argmax(max_probs, axis=1)[0])
    conf = float(max_probs[0][idx])

    pest_name = CLASS_NAMES[idx]

    if conf < 0.40:
        pest_name = "Unknown Pest"

    return {
        "pest_name": pest_name,
        "confidence": round(conf, 4),
        "annotated_image": annotated_path
    }