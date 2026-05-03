"""
prepare_dataset.py

Usage examples:
# 1) Pre-YOLO cleaning (default): run in original dataset root
python prepare_dataset.py --dataset_root "D:\projects\major\datasets\final_dataset"

# 2) Post-YOLO preparation (if crops already exist)
python prepare_dataset.py --dataset_root "D:\projects\major\datasets\final_dataset" --crops_root "D:\projects\major\datasets\final_dataset_crops" --output_root "D:\projects\major\datasets\final_dataset_ready" --mode post_yolo --target_size 224

"""

import os
import argparse
from pathlib import Path
from PIL import Image, ExifTags
import csv
import shutil
import numpy as np
import cv2
from tqdm import tqdm
from collections import defaultdict

# ----------------- CONFIG / DEFAULTS -----------------
DEFAULT_MIN_SIDE = 32         # images smaller than this flagged as tiny
DEFAULT_BLUR_THRESH = 30.0   # variance of Laplacian threshold (tune on your images)
DEFAULT_TARGET_SIZE = 360  # final classifier image size (square)
# ----------------------------------------------------

def fix_orientation_and_rgb(img: Image.Image) -> Image.Image:
    """Fix EXIF orientation if present and convert to RGB."""
    try:
        for orient in ExifTags.TAGS.keys():
            if ExifTags.TAGS[orient] == 'Orientation':
                orientation_key = orient
                break
        exif = img._getexif()
        if exif is not None:
            orientation = exif.get(orientation_key, None)
            if orientation == 3:
                img = img.rotate(180, expand=True)
            elif orientation == 6:
                img = img.rotate(270, expand=True)
            elif orientation == 8:
                img = img.rotate(90, expand=True)
    except Exception:
        pass
    return img.convert("RGB")

def is_blurry_cv2(path, blur_thresh):
    """Return True if image is blurry (variance of Laplacian below threshold)."""
    try:
        arr = np.fromfile(str(path), dtype=np.uint8)
        if arr.size == 0:
            return True
        img = cv2.imdecode(arr, cv2.IMREAD_GRAYSCALE)
        if img is None:
            return True
        fm = cv2.Laplacian(img, cv2.CV_64F).var()
        return fm < blur_thresh
    except Exception:
        return True

def safe_open_image(path):
    try:
        im = Image.open(path)
        return im
    except Exception:
        # try imread via cv2 fallback
        try:
            arr = np.fromfile(str(path), dtype=np.uint8)
            bgr = cv2.imdecode(arr, cv2.IMREAD_COLOR)
            if bgr is None:
                return None
            rgb = cv2.cvtColor(bgr, cv2.COLOR_BGR2RGB)
            return Image.fromarray(rgb)
        except Exception:
            return None

def ensure_dir(p: Path):
    p.mkdir(parents=True, exist_ok=True)

def preprocess_pre_yolo(dataset_root: Path, manifest_path: Path, review_dir: Path,
                        quarantine_dir: Path, min_side=DEFAULT_MIN_SIDE, blur_thresh=DEFAULT_BLUR_THRESH):
    """
    Walk train/val/test -> class folders and:
    - fix orientation & convert to RGB (saved in-place optionally or just checked)
    - detect corrupted files -> move to quarantine_dir
    - detect tiny images / blurry images -> move to review_dir
    - write manifest.csv with status flags
    """
    print("Running pre-YOLO preprocessing...")
    ensure_dir(review_dir)
    ensure_dir(quarantine_dir)

    rows = []
    image_exts = {".jpg", ".jpeg", ".png", ".bmp", ".tif", ".tiff", ".webp"}
    splits = []
    for s in ["train", "val", "test"]:
        if (dataset_root / s).exists():
            splits.append(s)

    for split in splits:
        split_dir = dataset_root / split
        for cls_dir in sorted([p for p in split_dir.iterdir() if p.is_dir()]):
            cls_name = cls_dir.name
            for img_path in tqdm(list(cls_dir.iterdir()), desc=f"Preprocess {split}/{cls_name}", unit="img"):
                if img_path.suffix.lower() not in image_exts:
                    continue
                flag = "ok"
                try:
                    im = safe_open_image(img_path)
                    if im is None:
                        flag = "corrupted"
                        shutil.move(str(img_path), str(quarantine_dir / img_path.name))
                        rows.append([split, cls_name, str(img_path), None, None, flag])
                        continue

                    # fix orientation & convert
                    im = fix_orientation_and_rgb(im)

                    w, h = im.size
                    if min(w, h) < min_side:
                        flag = "tiny"
                        shutil.move(str(img_path), str(review_dir / f"tiny__{img_path.name}"))
                        rows.append([split, cls_name, str(img_path), w, h, flag])
                        continue

                    # check blurry
                    fm = cv2.Laplacian(cv2.cvtColor(np.array(im), cv2.COLOR_RGB2GRAY), cv2.CV_64F).var()
                    if fm < blur_thresh:
                        flag = "blurry"
                        shutil.move(str(img_path), str(review_dir / f"blurry__{img_path.name}"))
                        rows.append([split, cls_name, str(img_path), w, h, flag])
                        continue

                    # If OK, write row (we don't overwrite file here to keep original safe)
                    rows.append([split, cls_name, str(img_path), w, h, flag])

                except Exception as e:
                    # any unexpected exception -> quarantine
                    flag = "corrupted"
                    try:
                        shutil.move(str(img_path), str(quarantine_dir / img_path.name))
                    except Exception:
                        pass
                    rows.append([split, cls_name, str(img_path), None, None, flag])

    # write manifest
    ensure_dir(manifest_path.parent)
    with open(manifest_path, "w", newline="", encoding="utf-8") as f:
        writer = csv.writer(f)
        writer.writerow(["split", "label", "original_path", "width", "height", "flag"])
        writer.writerows(rows)

    # class counts summary
    counts = defaultdict(int)
    for r in rows:
        if r[5] == "ok":
            counts[r[1]] += 1
    counts_path = manifest_path.parent / "class_counts_pre_yolo.csv"
    with open(counts_path, "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["class", "count_ok"])
        for cls, c in sorted(counts.items(), key=lambda x: x[0]):
            w.writerow([cls, c])

    print("Pre-YOLO manifest saved:", manifest_path)
    print("Quarantine dir:", quarantine_dir)
    print("Review dir (tiny/blurry):", review_dir)
    print("Class counts saved:", counts_path)
    return manifest_path, counts_path

def preprocess_post_yolo(crops_root: Path, output_root: Path, manifest_out: Path,
                         min_side=DEFAULT_MIN_SIDE, blur_thresh=DEFAULT_BLUR_THRESH,
                         target_size=DEFAULT_TARGET_SIZE, move_bad_to_review=True):
    """
    Read crops_root/{train,val,test}/{class}/*  -> resize crops to target_size and save
    into output_root/{split}/{class}/
    Write manifest_ready.csv with rows: split,label,orig_crop_path,ready_path,w,h,flag
    Moves tiny/blurry to crops_root/_review if flagged.
    """
    print("Running post-YOLO processing (resizing crops to classifier-ready images)...")
    ensure_dir(output_root)
    review_dir = crops_root / "_review"
    ensure_dir(review_dir)

    rows = []
    image_exts = {".jpg", ".jpeg", ".png", ".bmp", ".tif", ".tiff", ".webp"}
    splits = []
    for s in ["train", "val", "test"]:
        if (crops_root / s).exists():
            splits.append(s)

    for split in splits:
        for cls_dir in sorted([p for p in (crops_root / split).iterdir() if p.is_dir()]):
            cls_name = cls_dir.name
            out_cls_dir = output_root / split / cls_name
            ensure_dir(out_cls_dir)
            for img_path in tqdm(list(cls_dir.iterdir()), desc=f"Post-YOLO {split}/{cls_name}", unit="img"):
                if img_path.suffix.lower() not in image_exts:
                    continue
                flag = "ok"
                try:
                    im = safe_open_image(img_path)
                    if im is None:
                        flag = "corrupted"
                        # move to review
                        if move_bad_to_review:
                            shutil.move(str(img_path), str(review_dir / f"corrupted__{img_path.name}"))
                        rows.append([split, cls_name, str(img_path), None, None, flag])
                        continue

                    im = fix_orientation_and_rgb(im)
                    w, h = im.size
                    if min(w, h) < min_side:
                        flag = "tiny"
                        if move_bad_to_review:
                            shutil.move(str(img_path), str(review_dir / f"tiny__{img_path.name}"))
                        rows.append([split, cls_name, str(img_path), None, None, flag])
                        continue

                    fm = cv2.Laplacian(cv2.cvtColor(np.array(im), cv2.COLOR_RGB2GRAY), cv2.CV_64F).var()
                    if fm < blur_thresh:
                        flag = "blurry"
                        if move_bad_to_review:
                            shutil.move(str(img_path), str(review_dir / f"blurry__{img_path.name}"))
                        rows.append([split, cls_name, str(img_path), None, None, flag])
                        continue

                    # Resize to target_size (keep aspect by resize+center crop or direct resize)
                    # We'll use center-crop after resizing shorter side to target_size
                    # First resize so shorter side == target_size
                    w, h = im.size
                    if w < h:
                        new_w = target_size
                        new_h = int(h * (target_size / w))
                    else:
                        new_h = target_size
                        new_w = int(w * (target_size / h))
                    im_resized = im.resize((new_w, new_h), Image.BILINEAR)

                    # center crop to (target_size,target_size)
                    left = (new_w - target_size) // 2
                    top = (new_h - target_size) // 2
                    im_cropped = im_resized.crop((left, top, left + target_size, top + target_size))

                    # save as JPEG
                    out_name = img_path.stem + ".jpg"
                    out_path = out_cls_dir / out_name
                    im_cropped.save(out_path, quality=95)
                    rows.append([split, cls_name, str(img_path), str(out_path), target_size, target_size, flag])
                except Exception as e:
                    flag = "corrupted"
                    if move_bad_to_review:
                        try:
                            shutil.move(str(img_path), str(review_dir / f"error__{img_path.name}"))
                        except Exception:
                            pass
                    rows.append([split, cls_name, str(img_path), None, None, flag])

    # write manifest_out CSV
    ensure_dir(manifest_out.parent)
    with open(manifest_out, "w", newline="", encoding="utf-8") as f:
        writer = csv.writer(f)
        writer.writerow(["split", "label", "orig_crop_path", "ready_path", "width", "height", "flag"])
        writer.writerows(rows)

    # write class counts
    counts = defaultdict(int)
    for r in rows:
        if r[6] == "ok" and r[3] is not None:
            counts[r[1]] += 1
    counts_path = manifest_out.parent / "class_counts_ready.csv"
    with open(counts_path, "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["class", "count_ready"])
        for cls, c in sorted(counts.items(), key=lambda x: x[0]):
            w.writerow([cls, c])

    print("Post-YOLO ready manifest saved:", manifest_out)
    print("Class counts saved:", counts_path)
    print("Crops review dir:", review_dir)
    return manifest_out, counts_path

def main():
    p = argparse.ArgumentParser()
    p.add_argument("--dataset_root", type=str, required=True,
                   help="Original dataset root with train/val/test folders (class subfolders).")
    p.add_argument("--crops_root", type=str, default=None,
                   help="If YOLO crops already exist, point to crops root (with train/val/test). If not provided, pre-YOLO cleaning runs.")
    p.add_argument("--output_root", type=str, default=None,
                   help="Where to save ready dataset (post-YOLO). Default: <dataset_root>_ready")
    p.add_argument("--mode", type=str, default=None, choices=[None, "pre_yolo", "post_yolo"],
                   help="Override auto-detect. If omitted, script checks crops_root or presence of crops dir.")
    p.add_argument("--target_size", type=int, default=DEFAULT_TARGET_SIZE,
                   help="Target size for classifier images (square). Default 224.")
    p.add_argument("--min_side", type=int, default=DEFAULT_MIN_SIDE,
                   help="Minimum image side to accept.")
    p.add_argument("--blur_thresh", type=float, default=DEFAULT_BLUR_THRESH,
                   help="Variance of Laplacian threshold to flag blur.")
    args = p.parse_args()

    dataset_root = Path(args.dataset_root)
    if not dataset_root.exists():
        raise SystemExit("dataset_root not found: " + str(dataset_root))

    # decide flow
    crops_root = Path(args.crops_root) if args.crops_root else (dataset_root.parent / (dataset_root.name + "_crops"))
    # if crops_root provided explicitly and exists -> post_yolo
    # else if mode==post_yolo -> expect crops_root exists
    # else if crops_root exists -> post_yolo
    # else -> pre_yolo
    mode = args.mode
    if mode is None:
        if args.crops_root:
            if crops_root.exists():
                mode = "post_yolo"
            else:
                print("Provided crops_root does not exist. Running pre-YOLO cleaning instead.")
                mode = "pre_yolo"
        else:
            # default: look for dataset_root_crops
            if crops_root.exists():
                mode = "post_yolo"
            else:
                mode = "pre_yolo"

    if mode == "pre_yolo":
        review_dir = dataset_root / "review_images"
        quarantine_dir = dataset_root / "quarantine"
        manifest_path = dataset_root / "manifest_pre_yolo.csv"
        preprocess_pre_yolo(dataset_root, manifest_path, review_dir, quarantine_dir,
                            min_side=args.min_side, blur_thresh=args.blur_thresh)
        print("\nPRE-YOLO cleaning complete.")
        print("Next step: run YOLO detector on original images to produce crops (see your yolov8 crop script).")
        print("Once crops are ready, run this script again with --crops_root <crops_dir> --mode post_yolo to produce classifier-ready data.")
    else:
        # post_yolo
        if not crops_root.exists():
            raise SystemExit("Crops root not found: " + str(crops_root))
        output_root = Path(args.output_root) if args.output_root else (dataset_root.parent / (dataset_root.name + "_ready"))
        manifest_out = output_root / "manifest_ready.csv"
        preprocess_post_yolo(crops_root, output_root, manifest_out,
                             min_side=args.min_side, blur_thresh=args.blur_thresh,
                             target_size=args.target_size)
        print("\nPOST-YOLO preprocessing complete.")
        print("Ready dataset saved at:", output_root)
        print("Give this folder to teammates for direct training. They can use the manifest_ready.csv and class_counts_ready.csv.")
        print("Next recommended step: start training base classification models using these ready images (use ImageNet normalization in dataloader).")

if __name__ == "__main__":
    main()
