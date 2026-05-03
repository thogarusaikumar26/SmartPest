#!/usr/bin/env python3
"""
force_sanitize_pestopia_windows.py

Use:
# Dry-run (preview)
python force_sanitize_pestopia_windows.py --root "D:\projects\major\datasets\pestopia\Pest_Dataset" --subdirs . 

# Apply actual renames (after preview)
python force_sanitize_pestopia_windows.py --root "D:\projects\major\datasets\pestopia\Pest_Dataset" --subdirs . --apply

# Apply and merge into existing sanitized folders (use with caution)
python force_sanitize_pestopia_windows.py --root "D:\projects\major\datasets\pestopia\Pest_Dataset" --subdirs . --apply --merge

Notes:
- This forces case-only renames on Windows by renaming to a temporary name first.
- Mapping CSV: force_pestopia_sanitize_map.csv (created in cwd unless --mapping given).
"""
import os, shutil, argparse, csv, re, uuid, sys
from pathlib import Path

def sanitize_label(label):
    s = label.strip()
    s = re.sub(r'[\s\-/]+', '_', s)            # spaces/hyphens -> underscore
    s = re.sub(r'\(.*?\)', '', s)             # remove parentheses contents
    s = re.sub(r'[\"\'`:\*\?\<\>\|,\.]', '', s)
    s = re.sub(r'__+', '_', s)
    s = s.strip('_')
    s = s.lower()
    return s

def list_class_dirs(folder):
    return sorted([d for d in os.listdir(folder) if os.path.isdir(os.path.join(folder,d))])

def ensure_unique_move(src_item, dst_dir):
    # move src_item into dst_dir, avoid name collisions by appending suffix
    base = os.path.basename(src_item)
    candidate = os.path.join(dst_dir, base)
    if not os.path.exists(candidate):
        shutil.move(src_item, candidate)
        return candidate
    name, ext = os.path.splitext(base)
    i = 1
    while True:
        cand = os.path.join(dst_dir, f"{name}_{i}{ext}")
        if not os.path.exists(cand):
            shutil.move(src_item, cand)
            return cand
        i += 1

def perform_rename(src_abs, dst_abs, apply=False, merge=False):
    """
    Returns (action, message)
    Actions: will_rename, renamed, will_temp_rename, temp_renamed, conflict, merged, will_merge, skip
    """
    if not os.path.exists(src_abs):
        return ("skip", "source_missing")
    src_name = os.path.basename(src_abs)
    dst_name = os.path.basename(dst_abs)
    # exact same path
    if os.path.normcase(src_abs) == os.path.normcase(dst_abs) and src_abs == dst_abs:
        return ("skip", "same_path")
    # if dst exists
    if os.path.exists(dst_abs):
        # if same folder but different case only (Windows), we will still perform temp rename flow
        if os.path.normcase(src_abs) == os.path.normcase(dst_abs) and src_abs != dst_abs:
            # case-only difference in path; need temp rename
            tmp = src_abs + "__tmp__" + uuid.uuid4().hex[:8]
            if apply:
                try:
                    os.rename(src_abs, tmp)  # move to temp
                    os.rename(tmp, dst_abs)  # move to final (case change)
                    return ("renamed_case_only", "case-only rename applied")
                except Exception as e:
                    return ("error", f"case-only rename failed: {e}")
            else:
                return ("will_rename_case_only", "preview (case-only would rename via temp)")
        # dst exists and is different directory
        if not merge:
            return ("conflict", "target_exists")
        # merge requested
        if apply:
            # move contents from src into dst
            for item in os.listdir(src_abs):
                src_item = os.path.join(src_abs, item)
                ensure_unique_move(src_item, dst_abs)
            try:
                os.rmdir(src_abs)
                return ("merged", "moved_contents")
            except Exception as e:
                return ("merged_but_not_removed", str(e))
        else:
            return ("will_merge", "preview merge")
    else:
        # dst does not exist -> normal rename (but on Windows pure-case change may need temp step)
        # If only case differs and filesystem is case-insensitive, os.rename may do nothing; still try temp flow
        if os.path.normcase(src_abs) == os.path.normcase(dst_abs):
            # case-only rename situation
            tmp = src_abs + "__tmp__" + uuid.uuid4().hex[:8]
            if apply:
                try:
                    os.rename(src_abs, tmp)
                    os.rename(tmp, dst_abs)
                    return ("renamed_case_only", "case-only rename applied via temp")
                except Exception as e:
                    return ("error", f"case-only rename failed: {e}")
            else:
                return ("will_rename_case_only", "preview (case-only would rename via temp)")
        else:
            if apply:
                try:
                    os.rename(src_abs, dst_abs)
                    return ("renamed", "ok")
                except Exception as e:
                    return ("error", str(e))
            else:
                return ("will_rename", "preview")

def main():
    p = argparse.ArgumentParser()
    p.add_argument("--root", "-r", required=True, help="root folder containing class folders (or parent of train/val/test)")
    p.add_argument("--subdirs", "-s", nargs="+", default=["train","val","test"], help="subfolders to process; use '.' if classes are directly under root")
    p.add_argument("--apply", action="store_true", help="actually perform renames")
    p.add_argument("--merge", action="store_true", help="merge contents into target when target exists")
    p.add_argument("--mapping", default="force_pestopia_sanitize_map.csv", help="output CSV mapping path")
    args = p.parse_args()

    root = args.root
    subdirs = args.subdirs

    rows = []
    any_found = False
    for part in subdirs:
        folder = os.path.join(root, part) if part != "." else root
        if not os.path.isdir(folder):
            # skip missing split but continue
            continue
        any_found = True
        class_dirs = list_class_dirs(folder)
        for orig in class_dirs:
            orig_abs = os.path.join(folder, orig)
            sanitized = sanitize_label(orig)
            dst_abs = os.path.join(folder, sanitized)
            # If sanitized matches exactly original (including case), skip
            if orig == sanitized:
                rows.append((part, orig, sanitized, os.path.relpath(orig_abs), os.path.relpath(dst_abs), "skip", "already_sanitized_exact"))
                continue
            action, msg = perform_rename(orig_abs, dst_abs, apply=args.apply, merge=args.merge)
            rows.append((part, orig, sanitized, os.path.relpath(orig_abs), os.path.relpath(dst_abs), action, msg))
    if not any_found:
        print("No class directories found under the provided root/subdirs.")
        sys.exit(0)

    # write mapping CSV
    with open(args.mapping, "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["split","orig_label","sanitized_label","src_rel","dst_rel","action","message"])
        for r in rows:
            w.writerow(r)

    # print short summary
    print("Mapping written to:", args.mapping)
    counts = {}
    for r in rows:
        counts[r[5]] = counts.get(r[5], 0) + 1
    print("Summary:")
    for k,v in sorted(counts.items(), key=lambda x:-x[1]):
        print(f"  {k:20} : {v}")
    # print first 100 lines
    print("\nSample actions (first 200):")
    for r in rows[:200]:
        print(f"{r[5]:12} | {r[0]:6} | {r[1]} -> {r[2]} | {r[6]}")

if __name__ == "__main__":
    main()
