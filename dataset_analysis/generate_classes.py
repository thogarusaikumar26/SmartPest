import os
import argparse

def collect_classes(root, merge_all=False):
    """
    Collect class names from dataset directory.
    If merge_all=True, will check subfolders like train/val/test.
    """
    classes = set()

    if merge_all:
        # Scan all subdirectories (train/val/test style)
        for sub in ["train", "val", "test"]:
            subdir = os.path.join(root, sub)
            if os.path.isdir(subdir):
                for entry in os.listdir(subdir):
                    if os.path.isdir(os.path.join(subdir, entry)):
                        classes.add(entry)
    else:
        # Scan only the given root (pestopia case)
        for entry in os.listdir(root):
            if os.path.isdir(os.path.join(root, entry)):
                classes.add(entry)

    return sorted(list(classes))


def write_txt(classes, dataset_name, root):
    """
    Write collected classes into a TXT file in the dataset folder.
    """
    out_path = os.path.join(root, f"{dataset_name}_classes.txt")
    with open(out_path, "w", encoding="utf-8") as f:
        for cls in classes:
            f.write(cls + "\n")
    print(f"[✔] Saved {len(classes)} classes → {out_path}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Generate class names into TXT file")
    parser.add_argument("--root", required=True, help="Dataset root directory")
    parser.add_argument("--name", required=True, help="Dataset name (e.g., pestopia or ip102)")
    parser.add_argument("--merge", action="store_true", help="Merge across train/val/test if present")
    args = parser.parse_args()

    classes = collect_classes(args.root, merge_all=args.merge)
    if not classes:
        print("No class directories found!")
    else:
        write_txt(classes, args.name, args.root)
