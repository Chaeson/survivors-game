"""Prepare Godot's generated iPhone target: display name, launch screen and plist cleanup."""
import argparse
import plistlib
import shutil
from pathlib import Path
from xml.etree import ElementTree


def configure_launch_screen(project: Path, target: Path) -> None:
    """Use the lobby background during native startup, including on tall iPhones."""
    images = target / "Images.xcassets/SplashImage.imageset"
    for scale in ("2x", "3x"):
        shutil.copyfile(project / "assets/backgrounds/forest_title.png", images / f"splash@{scale}.png")
    storyboard = target / "Launch Screen.storyboard"
    tree = ElementTree.parse(storyboard)
    image = tree.find(".//imageView[@image='SplashImage']")
    if image is None:
        raise RuntimeError("Godot launch screen changed")
    image.set("contentMode", "scaleAspectFill")
    tree.write(storyboard, encoding="UTF-8", xml_declaration=True)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--release", action="store_true", help="Prepare the App Store export instead of the device build")
    args = parser.parse_args()
    project = Path(__file__).resolve().parents[1]
    root = project / ("build/appstore/ios" if args.release else "build/ios")
    path = root / "NightfallSurvivors/NightfallSurvivors-Info.plist"
    with path.open("rb") as source:
        info = plistlib.load(source)
    info["CFBundleDisplayName"] = "밤의 숲"
    info["CFBundleDevelopmentRegion"] = "ko"
    info["CFBundleLocalizations"] = ["ko"]
    configure_launch_screen(project, path.parent)
    # Leave real descriptions intact if a future feature uses these capabilities.
    for key in (
        "NSCameraUsageDescription",
        "NSMicrophoneUsageDescription",
        "NSPhotoLibraryUsageDescription",
    ):
        if info.get(key) == "":
            del info[key]
    with path.open("wb") as destination:
        plistlib.dump(info, destination, sort_keys=False)


if __name__ == "__main__":
    main()
