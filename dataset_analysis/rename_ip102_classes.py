#!/usr/bin/env python3
"""
rename_ip102_classes.py

Usage examples:
# Preview what will happen (recommended)
python rename_ip102_classes.py --root /path/to/classification --classes classes.txt

# Apply the renames (after previewing)
python rename_ip102_classes.py --root /path/to/classification --classes classes.txt --apply

# If you want to merge contents when target exists (use with caution)
python rename_ip102_classes.py --root /path/to/classification --classes classes.txt --apply --merge

Notes:
- This maps numeric folder '0' -> first label in classes.txt, '1' -> second label, ...
- Default subfolders checked: train, val, test (you can change with --subdirs).
"""
import os, csv, argparse, shutil, sys
from pathlib import Path

def parse_classes_file(path):
    classes = []
    with open(path, encoding="utf-8") as f:
        for raw in f:
            line = raw.strip()
            if not line or line.startswith("#"): 
                continue
            # remove leading numeric index if present
            parts = line.split()
            if parts[0].isdigit():
                label = " ".join(parts[1:]).strip()
            else:
                label = line
            # normalize whitespace
            label = " ".join(label.split())
            classes.append(label)
    return classes

def sanitize_label(label):
    # filesystem-safe: lowercase, replace spaces and slashes with underscore, remove problematic chars
    s = label.strip()
    s = s.replace(" ", "_").replace("/", "_").replace("\\", "_")
    # remove characters that are often problematic in filenames
    for ch in ['"', "'", "`", ":", "*", "?", "<", ">", "|"]:
        s = s.replace(ch, "")
    s = s.strip().lower()
    return s

def find_numeric_dirs(path):
    dirs = []
    for entry in os.listdir(path):
        full = os.path.join(path, entry)
        if os.path.isdir(full) and entry.isdigit():
            dirs.append(entry)
    return sorted(dirs, key=lambda x: int(x))

def plan_renames(root, classes, subdirs, sanitize):
    plan = []  # tuples: (src_dir_abs, dst_dir_abs, src_rel, dst_rel, idx, dst_label)
    for part in subdirs:
        folder = os.path.join(root, part)
        if not os.path.isdir(folder):
            # skip missing splits but not fatal
            continue
        numeric_dirs = find_numeric_dirs(folder)
        for n in numeric_dirs:
            idx = int(n)
            if idx < 0:
                continue
            if idx >= len(classes):
                # no label available for this index
                plan.append((os.path.join(folder,n), None, os.path.join(part,n), None, idx, None))
                continue
            label = classes[idx]
            dst_label = sanitize_label(label) if sanitize else label
            dst = os.path.join(folder, dst_label)
            plan.append((os.path.join(folder,n), dst, os.path.join(part,n), os.path.join(part,dst_label), idx, dst_label))
    return plan

def apply_plan(plan, apply=False, merge=False, mapping_csv="rename_mapping.csv"):
    # write mapping (src_rel,dst_rel,idx,dst_label,action,status,message)
    rows = []
    for src_abs, dst_abs, src_rel, dst_rel, idx, dst_label in plan:
        if dst_abs is None:
            rows.append((src_rel, "", idx, "", "skip", f"no class for index {idx}"))
            continue
        if not os.path.exists(src_abs):
            rows.append((src_rel, dst_rel, idx, dst_label, "skip", "source missing"))
            continue
        if os.path.exists(dst_abs):
            if os.path.samefile(src_abs, dst_abs):
                rows.append((src_rel, dst_rel, idx, dst_label, "skip", "already same"))
                continue
            if not merge:
                rows.append((src_rel, dst_rel, idx, dst_label, "conflict", "target exists, use --merge to combine"))
                continue
            else:
                # merge contents: move files from src into dst, then remove src
                if apply:
                    for item in os.listdir(src_abs):
                        src_item = os.path.join(src_abs, item)
                        dst_item = os.path.join(dst_abs, item)
                        # if dst_item exists, keep src_item name by adding suffix
                        if os.path.exists(dst_item):
                            base, ext = os.path.splitext(item)
                            i = 1
                            while True:
                                candidate = os.path.join(dst_abs, f"{base}_{i}{ext}")
                                if not os.path.exists(candidate):
                                    dst_item = candidate
                                    break
                                i += 1
                        shutil.move(src_item, dst_item)
                    try:
                        os.rmdir(src_abs)
                        rows.append((src_rel, dst_rel, idx, dst_label, "merged", "moved contents and removed source"))
                    except Exception as e:
                        rows.append((src_rel, dst_rel, idx, dst_label, "merged_but_not_removed", str(e)))
                else:
                    rows.append((src_rel, dst_rel, idx, dst_label, "will_merge", "preview mode"))
                continue
        # no conflict -> rename
        if apply:
            try:
                shutil.move(src_abs, dst_abs)
                rows.append((src_rel, dst_rel, idx, dst_label, "renamed", "OK"))
            except Exception as e:
                rows.append((src_rel, dst_rel, idx, dst_label, "error", str(e)))
        else:
            rows.append((src_rel, dst_rel, idx, dst_label, "will_rename", "preview"))
    # write mapping CSV
    with open(mapping_csv, "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["src_rel","dst_rel","index","dst_label","action","message"])
        for r in rows:
            w.writerow(r)
    return rows

def print_plan(rows):
    print("\nPlanned actions (preview):")
    max_show = 500
    for r in rows:
        src, dst, idx, dst_label, action, msg = r
        print(f"{action.upper():12}  {src} -> {dst}  idx={idx} label='{dst_label}'  ({msg})")
    print("\nSummary written to rename_mapping.csv (open it to review).")

def main():
    parser = argparse.ArgumentParser(description="Rename numeric class folders to human-readable labels.")
    parser.add_argument("--root", "-r", required=True, help="root folder containing train/val/test")
    parser.add_argument("--classes", "-c", required=True, help="classes.txt file (one class per line, optional leading index)")
    parser.add_argument("--subdirs", "-s", nargs="+", default=["train","val","test"], help="subfolders to operate on")
    parser.add_argument("--no-sanitize", dest="sanitize", action="store_false", help="do not sanitize label names (keep exactly as in classes.txt)")
    parser.add_argument("--apply", action="store_true", help="actually perform the renames (default: dry-run preview only)")
    parser.add_argument("--merge", action="store_true", help="if target exists, merge contents from source into target (use with caution)")
    parser.add_argument("--mapping", default="rename_mapping.csv", help="mapping CSV output")
    args = parser.parse_args()

    classes = parse_classes_file(args.classes)
    if not classes:
        print("No classes parsed from", args.classes)
        sys.exit(1)

    plan = plan_renames(args.root, classes, args.subdirs, args.sanitize)
    if not plan:
        print("No numeric class folders found under the provided root/subdirs.")
        sys.exit(0)

    rows = apply_plan(plan, apply=args.apply, merge=args.merge, mapping_csv=args.mapping)
    print_plan(rows)
    if not args.apply:
        print("\nDRY RUN (no filesystem changes). Rerun with --apply to execute.")
    else:
        print("\nRenames applied. Mapping file:", args.mapping)

if __name__ == "__main__":
    main()
