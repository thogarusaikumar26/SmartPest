import os
import zipfile
import shutil
import yaml

# === CONFIGURATION ===
zip_files = [
    r"C:\Users\T.Tejaswini\Downloads\My First Project.v1i.yolov8.zip",
    r"C:\Users\T.Tejaswini\Downloads\My First Project.v2i.yolov8.zip",
    r"C:\Users\T.Tejaswini\Downloads\Project_1.v2i.yolov8.zip"
]
output_dir = r"D:\projects\major\datasets\merged_pest_dataset"
merged_images_dir = os.path.join(output_dir, "train", "images")
merged_labels_dir = os.path.join(output_dir, "train", "labels")

# === STEP 1: PREPARE OUTPUT FOLDERS ===
os.makedirs(merged_images_dir, exist_ok=True)
os.makedirs(merged_labels_dir, exist_ok=True)

# === STEP 2: EXTRACT AND MERGE ===
for i, zip_path in enumerate(zip_files, start=1):
    extract_path = os.path.join(output_dir, f"temp_{i}")
    print(f"📦 Extracting {zip_path} ...")
    with zipfile.ZipFile(zip_path, 'r') as zip_ref:
        zip_ref.extractall(extract_path)

    # Locate the folder that has both 'images' and 'labels'
    train_path = None
    for root, dirs, files in os.walk(extract_path):
        if "images" in dirs and "labels" in dirs:
            train_path = root
            break

    if train_path is None:
        print(f"⚠️ Skipping {zip_path} — no images/labels found.")
        continue

    img_src = os.path.join(train_path, "images")
    lbl_src = os.path.join(train_path, "labels")

    # Copy images
    for file in os.listdir(img_src):
        src_path = os.path.join(img_src, file)
        dst_path = os.path.join(merged_images_dir, f"{i}_{file}")  # rename to avoid overlap
        shutil.copy(src_path, dst_path)

    # Copy labels
    for file in os.listdir(lbl_src):
        src_path = os.path.join(lbl_src, file)
        dst_path = os.path.join(merged_labels_dir, f"{i}_{file}")  # rename to match images
        shutil.copy(src_path, dst_path)

    print(f"✅ Added dataset {i}")

# === STEP 3: CREATE data.yaml ===
data_yaml = {
    "train": "./train/images",
    "val": "./train/images",
    "nc": 131,  # total number of pest classes (update if needed)
    "names": [f"pest_{i}" for i in range(131)]  # placeholder names
}

yaml_path = os.path.join(output_dir, "data.yaml")
with open(yaml_path, "w") as f:
    yaml.dump(data_yaml, f)

print("\n✅ Merging complete!")
print(f"📂 Final dataset saved at: {output_dir}")
print(f"🧾 YAML file: {yaml_path}")
