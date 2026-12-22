"""Prepare Godot's generated iPhone target and connect the native store."""
import argparse
import os
import plistlib
import shutil
from pathlib import Path
from xml.etree import ElementTree


def configure_local_testing(project: Path) -> None:
    """Give Xcode its own test scheme without packaging test data into the app."""
    root = project / "build/ios"
    schemes = root / "NightfallSurvivors.xcodeproj/xcshareddata/xcschemes"
    scheme = ElementTree.parse(schemes / "NightfallSurvivors.xcscheme")
    launch = scheme.find("LaunchAction")
    if launch is None:
        raise RuntimeError("Godot iOS launch scheme changed")
    shutil.copyfile(project / "tools/Nightfall.storekit", root / "Nightfall.storekit")
    ElementTree.SubElement(
        launch, "StoreKitConfigurationFileReference", identifier="../../Nightfall.storekit"
    )
    scheme.write(schemes / "NightfallLocalStore.xcscheme", encoding="UTF-8", xml_declaration=True)


def configure_store(project: Path, include_ads: bool) -> None:
    root = project / "build/ios"
    target = root / "NightfallSurvivors"
    # Godot exports these two compilation units as stubs on every export.
    stub = target / "dummy.swift"
    source = stub.read_text().split("// Nightfall store bridge")[0].rstrip()
    native = (project / "tools/ios_store.swift").read_text()
    stub.write_text(source + "\n\n// Nightfall store bridge\n" + native)
    entry = target / "dummy.cpp"
    code = entry.read_text()
    anchor = "void godot_apple_embedded_plugins_initialize() {"
    if "nightfall_store_start" not in code:
        if code.count(anchor) != 1:
            raise RuntimeError("Godot iOS plugin entry point changed")
        hook = 'extern "C" void nightfall_store_start();\n' + anchor + '\n\tnightfall_store_start();'
        entry.write_text(code.replace(anchor, hook))
    pbx = root / "NightfallSurvivors.xcodeproj/project.pbxproj"
    text = pbx.read_text()
    if "GoogleMobileAds" in text:
        if not include_ads:
            raise RuntimeError("Export a fresh iOS project before disabling the ads SDK")
        return
    if not include_ads:
        return
    package = "B10000000000000000000001"
    product = "B10000000000000000000002"
    binary = "B10000000000000000000003"
    refs = f"""
        {package} = {{isa = XCRemoteSwiftPackageReference; repositoryURL = "https://github.com/googleads/swift-package-manager-google-mobile-ads.git"; requirement = {{kind = exactVersion; version = 13.13.0; }}; }};
        {product} = {{isa = XCSwiftPackageProductDependency; package = {package}; productName = GoogleMobileAds; }};
        {binary} = {{isa = PBXBuildFile; productRef = {product}; }};
"""
    changes = {
        "/* Begin PBXBuildFile section */": refs,
        "isa = PBXProject;": f"\n\t\t\tpackageReferences = ({package},);",
        "isa = PBXNativeTarget;": f"\n\t\t\tpackageProductDependencies = ({product},);",
        "isa = PBXFrameworksBuildPhase;\n\t\t\tbuildActionMask = 2147483647;\n\t\t\tfiles = (": f"\n\t\t\t\t{binary},",
    }
    for key, value in changes.items():
        if text.count(key) != 1:
            raise RuntimeError(f"Unexpected Godot Xcode template near {key}")
        text = text.replace(key, key + value)
    text = text.replace('OTHER_LDFLAGS = "', 'OTHER_LDFLAGS = "-ObjC ')
    pbx.write_text(text)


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
    parser.add_argument("--release", action="store_true", help="Prepare a clean, offline App Store export")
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
    include_ads = not args.release and os.environ.get("NIGHTFALL_TEST_ADS", "1") == "1"
    if args.release:
        pbx = (root / "NightfallSurvivors.xcodeproj/project.pbxproj").read_text()
        swift = (path.parent / "dummy.swift").read_text()
        if "GoogleMobileAds" in pbx or "nightfall_store_start" in swift or (root / "Nightfall.storekit").exists():
            raise RuntimeError("Unexpected test store or ads in release. Re-export with tools/archive-ios.sh")
    else:
        configure_store(project, include_ads)
        configure_local_testing(project)
    if include_ads:
        info["GADApplicationIdentifier"] = "ca-app-pub-3940256099942544~1458002511"
        info["GADDelayAppMeasurementInit"] = True
    else:
        info.pop("GADApplicationIdentifier", None)
        info.pop("GADDelayAppMeasurementInit", None)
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
