"""Render artwork/preview, validate store assets and create the publishing ZIP.

Requires Python, Pillow (validation only), Playwright and its Chromium browser.
Capture Flutter screenshots and run export_images.ps1 first; see ../README.md.
"""
import csv
import hashlib
import html
import json
import re
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile

from PIL import Image
from playwright.sync_api import sync_playwright

PACK = Path(__file__).resolve().parents[1]
REPO = PACK.parent
SHOTS = {
    "01-overview": "Monthly overview with recorded income, outgoings and balance in rand",
    "02-budget": "Monthly budget planner with income and custom spending categories",
    "03-transactions": "Recorded transactions with amounts in rand, search and category filters",
    "04-savings-goals": "Savings targets and recorded contributions towards an emergency fund and holiday",
    "05-annual-report": "Annual report with recorded income, outgoings and cash-flow chart",
    "06-dark-mode": "Ledger monthly overview using the dark appearance",
    "07-allocation-chart": "Doughnut chart showing recorded outgoings by budget classification",
}
DEVICES = {"phone": (1080, 1920), "tablet-7-inch": (1440, 2560), "tablet-10-inch": (1920, 1080)}


def build():
    graphics = PACK / "graphics"
    with sync_playwright() as playwright:
        browser = playwright.chromium.launch()
        page = browser.new_page(viewport={"width": 1024, "height": 500}, device_scale_factor=1)
        page.goto((PACK / "source/feature-graphic.html").as_uri())
        page.wait_for_function("Array.from(document.images).every(i => i.complete && i.naturalWidth > 0)")
        page.screenshot(path=str(graphics / "feature-graphic-1024x500.png"))
        page.locator("h1").evaluate("e => e.innerHTML = 'Make room.<br><span class=\"accent\">For your goals.</span>'")
        page.locator(".detail").evaluate("e => e.textContent = 'Savings targets. Progress you can see.'")
        page.screenshot(path=str(graphics / "feature-graphic-goals-1024x500.png"))
        images = []
        for device, dimensions in DEVICES.items():
            tiles = []
            for name, description in SHOTS.items():
                path = f"screenshots/{device}/{name}.png"
                tiles.append(f'<figure><img src="{path}" alt="{html.escape(description)}"><figcaption>{name}</figcaption></figure>')
            images.append(f'<section><h2>{device} <small>{dimensions[0]} × {dimensions[1]} px</small></h2><div class="shots">{"".join(tiles)}</div></section>')
        preview = '''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Ledger — Google Play publishing pack</title><style>
*{box-sizing:border-box}body{margin:0;background:#edf2ef;color:#17253a;font:16px/1.5 system-ui,sans-serif}
main{max-width:1600px;margin:auto;padding:36px}h1{margin:0;color:#166b64;font-size:40px}h2{margin:32px 0 16px}h2 small{font-weight:400;font-size:15px}
.banners{display:flex;gap:20px;align-items:center}.banners img{width:43%;height:auto}.banners .icon{width:9%;border-radius:16px}
.shots{display:grid;grid-template-columns:repeat(7,minmax(0,1fr));gap:16px}figure{margin:0}figure img{display:block;width:100%;height:auto;border:1px solid #d1ddd7}figcaption{font-size:12px;margin-top:8px}
a{color:#105c55}p{max-width:850px}footer{margin-top:32px;font-size:13px}@media(max-width:900px){main{padding:20px}.shots{grid-template-columns:repeat(2,minmax(0,1fr))}.banners{flex-wrap:wrap}.banners img{width:100%}.banners .icon{width:80px}}
</style><main><h1>Ledger.</h1><p>Google Play publishing pack · BuildMyApp · Free app · English (United Kingdom)</p>
<p>Actual Flutter screens, fictional financial data. Seven captures per device class. Tablet screenshots use their own layouts. No banking connection is implied.</p>
<div class="banners"><img class="icon" src="graphics/app-icon-512.png" alt="Ledger wallet logo"><img src="graphics/feature-graphic-1024x500.png" alt="Your money. A clearer plan."><img src="graphics/feature-graphic-goals-1024x500.png" alt="Make room. For your goals."></div>
''' + "".join(images) + '<footer>Copy: <a href="listing/en-GB/full-description.txt">Full description</a> · <a href="README.md">Upload instructions and release checks</a>. Screenshots are widget renders, not physical-device captures.</footer></main></html>'
        (PACK / "preview.html").write_text(preview, encoding="utf-8")
        page.set_viewport_size({"width": 1600, "height": 1100})
        page.goto((PACK / "preview.html").as_uri())
        page.wait_for_function("Array.from(document.images).every(i => i.complete && i.naturalWidth > 0)")
        page.screenshot(path=str(PACK / "preview-contact-sheet.jpg"), full_page=True, type="jpeg", quality=85)
        # Verify the public policy remains readable without horizontal scrolling.
        for width in (360, 1280):
            page.set_viewport_size({"width": width, "height": 800})
            page.goto((REPO / "docs/privacy-policy.html").as_uri())
            assert page.locator("h1").inner_text() == "Privacy policy"
            assert page.locator('a[href="mailto:gawiethirion0812@gmail.com"]').count() >= 1
            assert page.evaluate("document.documentElement.scrollWidth <= innerWidth")
        browser.close()

    records = []
    for path in sorted((PACK / "screenshots").rglob("*.png")):
        relative = path.relative_to(PACK)
        device = relative.parts[1]
        with Image.open(path) as image:
            assert image.size == DEVICES[device], (relative, image.size)
            assert image.mode == "RGB", (relative, image.mode, "Run export_images.ps1")
        assert path.stat().st_size <= 8 * 1024 * 1024
        records.append(record(path, SHOTS[path.stem]))
    for device in DEVICES:
        assert len(list((PACK / "screenshots" / device).glob("*.png"))) == len(SHOTS)
    for name in ("feature-graphic-1024x500.png", "feature-graphic-goals-1024x500.png"):
        path = graphics / name
        with Image.open(path) as image:
            assert image.size == (1024, 500) and image.mode == "RGB"
        records.append(record(path, "Ledger budgeting artwork with a mint allocation ring on teal"))
    icon = graphics / "app-icon-512.png"
    with Image.open(icon) as image:
        assert image.size == (512, 512) and image.mode == "RGBA"
    assert icon.stat().st_size <= 1024 * 1024
    records.append(record(icon, "Ledger white wallet and allocation mark on teal"))
    for filename, limit in (("title.txt", 30), ("short-description.txt", 80), ("full-description.txt", 4000), ("release-notes.txt", 500)):
        value = (PACK / "listing/en-GB" / filename).read_text(encoding="utf-8").strip()
        assert 0 < len(value) <= limit, (filename, len(value), limit)
    # Keep the two copies of policy disclosures aligned.
    policy_text = (REPO / "mobile/lib/privacy_policy.dart").read_text(encoding="utf-8")
    web_policy = html.unescape(re.sub(r"<[^>]+>", "", (REPO / "docs/privacy-policy.html").read_text(encoding="utf-8")))
    for title, paragraph in re.findall(r"_PolicySection\(\s*'([^']+)',\s*'([^']+)',", policy_text):
        if title != "Contact":
            assert title in web_policy and paragraph in web_policy, title
    (PACK / "asset-manifest.json").write_text(json.dumps(records, indent=2) + "\n", encoding="utf-8")
    with (PACK / "alt-text.csv").open("w", newline="", encoding="utf-8") as stream:
        writer = csv.writer(stream)
        writer.writerow(["file", "alt_text"])
        writer.writerows((row["file"], row["altText"]) for row in records)
    archive = PACK / "ledger-play-store-pack.zip"
    with ZipFile(archive, "w", ZIP_DEFLATED) as zip_file:
        for path in sorted(PACK.rglob("*")):
            if path.is_file() and path != archive and "__pycache__" not in path.parts:
                zip_file.write(path, path.relative_to(PACK))
        for path in sorted((REPO / "docs").rglob("*")):
            if path.is_file():
                zip_file.write(path, Path("privacy-site") / path.relative_to(REPO / "docs"))
        zip_file.write(REPO / "mobile/tool/capture_store_test.dart", "source/capture_store_test.dart")
    with ZipFile(archive) as zip_file:
        assert zip_file.testzip() is None
    print(f"Validated {len(records)} upload assets, listing limits, matching privacy disclosures, responsive HTML and ZIP integrity.")
    print(f"ZIP: {archive} ({archive.stat().st_size:,} bytes)")


def record(path, description):
    assert len(description) <= 140
    with Image.open(path) as image:
        dimensions = list(image.size)
    return {"file": path.relative_to(PACK).as_posix(), "dimensions": dimensions, "bytes": path.stat().st_size,
            "sha256": hashlib.sha256(path.read_bytes()).hexdigest(), "altText": description}


if __name__ == "__main__":
    build()
