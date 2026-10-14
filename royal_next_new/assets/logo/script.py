
from PIL import Image
import os

def resize_image(image_path, output_folder):
    resolutions = {
        "40x40": (40, 40),
        "60x60": (60, 60),
        "29x29": (29, 29),
        "58x58": (58, 58),
        "87x87": (87, 87),
        "80x80": (80, 80),
        "120x120": (120, 120),
        "180x180": (180, 180),
        "20x20": (20, 20),
        "76x76": (76, 76),
        "152x152": (152, 152),
        "167x167": (167, 167),
        "1024x1024": (1024, 1024),
    }

    # Open the image
    with Image.open(image_path) as img:
        # Ensure the output folder exists
        os.makedirs(output_folder, exist_ok=True)
        
        # Resize the image to each resolution
        for name, size in resolutions.items():
            resized_img = img.resize(size)
            output_path = os.path.join(output_folder, f"{name}.png")
            resized_img.save(output_path)
            print(f"Saved {name} resolution image to {output_path}")

if __name__ == "__main__":
    image_path = input("Enter the path of the image: ")
    output_folder = input("Enter the output folder path: ")
    resize_image(image_path, output_folder)
