import os
import shutil

# List of input image paths
image_paths = [
r"D:\projects\major\datasets\final_dataset\test\aphids\17086.jpg",
r"D:\projects\major\datasets\final_dataset\test\alfalfa_weevil\30348.jpg",
r"D:\projects\major\datasets\final_dataset\test\alfalfa_seed_chalcid\40040.jpg",
r"D:\projects\major\datasets\final_dataset\test\alfalfa_plant_bug\31867.jpg",
r"D:\projects\major\datasets\final_dataset\test\aleurocanthus_spiniferus\61059.jpg",
r"D:\projects\major\datasets\final_dataset\test\adristyrannus\64015.jpg",
r"D:\projects\major\datasets\final_dataset\test\aphis_citricola_vander_goot\65185.jpg",
r"D:\projects\major\datasets\final_dataset\test\army_worm\16035.jpg",
r"D:\projects\major\datasets\final_dataset\test\beet_fly\25859.jpg",
r"D:\projects\major\datasets\final_dataset\test\beet_army_worm\27615.jpg",
r"D:\projects\major\datasets\final_dataset\test\black_cutworm\11999.jpg",
r"D:\projects\major\datasets\final_dataset\test\black_hairy\Aug_Pericallia ricini Fabricius (form 1)_221.jpg",
r"D:\projects\major\datasets\final_dataset\test\bollworm\jpg_67 - Copy (2).jpg",
r"D:\projects\major\datasets\final_dataset\test\cutworm\24.fad06s04.jpg",
r"D:\projects\major\datasets\final_dataset\test\grasshopper\jpg_20 - Copy (2).jpg",
r"D:\projects\major\datasets\final_dataset\test\grain_spreader_thrips\07869.jpg",
r"D:\projects\major\datasets\final_dataset\test\jute_aphid\Aug_Aphis gossypii Glover_38.jpg",
r"D:\projects\major\datasets\final_dataset\test\locust\LocustImage8.jpeg",
r"D:\projects\major\datasets\final_dataset\test\lycorma_delicatula\44703.jpg",
r"D:\projects\major\datasets\final_dataset\test\meadow_moth\29630.jpg",
r"D:\projects\major\datasets\final_dataset\test\peach_borer\21759.jpg"
]

# Folder to copy all input images into
target_folder = r"D:\projects\major\datasets\input_images"
os.makedirs(target_folder, exist_ok=True)

for path in image_paths:
    if os.path.exists(path):
        filename = os.path.basename(path)
        dest = os.path.join(target_folder, filename)
        shutil.copy2(path, dest)
        print(f"Copied: {filename}")
    else:
        print(f"Missing: {path}")

print("\n✅ All available images copied to:", target_folder)
