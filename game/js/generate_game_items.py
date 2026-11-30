import json
import re
import sys
from pathlib import Path


def normalize_asset_path(raw_path: str | None) -> str:
    if not raw_path:
        return ""
    cleaned = raw_path.strip().replace("\\", "/")
    cleaned = re.sub(r"^(\.\./|\./)+", "", cleaned)
    assets_idx = cleaned.find("assets/")
    if assets_idx > 0:
        cleaned = cleaned[assets_idx:]
    elif not cleaned.startswith("assets/"):
        cleaned = f"assets/{cleaned}"
    return cleaned


def extract_base_letter(raw_letter: str | None) -> str:
    if not raw_letter:
        return ""
    trimmed = raw_letter.strip()
    return trimmed[0] if trimmed else ""


def load_source_records(source_file: Path) -> list[dict]:
    content = source_file.read_text(encoding="utf-8").strip()

    if content.startswith("["):
        data = json.loads(content)
        if isinstance(data, list):
            return [row for row in data if isinstance(row, dict)]

    match = re.search(r"gameData\s*=\s*(\[[\s\S]*?\]);", content)
    if match:
        js_array = match.group(1)
        normalized_json = re.sub(r"([{,]\s*)([A-Za-z0-9_]+)\s*:", r'\1"\2":', js_array)
        normalized_json = re.sub(r",\s*([\]}])", r"\1", normalized_json)
        data = json.loads(normalized_json)
        if isinstance(data, list):
            return [row for row in data if isinstance(row, dict)]

    raise ValueError("تعذر التعرف على بنية البيانات داخل ملف المصدر.")


def convert_record_to_unified_item(row: dict) -> dict:
    has_game_shape = any(
        k in row for k in ("imagePath", "audioPath", "pictureAudioPath")
    )

    item_id = str(row.get("id") or row.get("word") or "").strip()
    letter = extract_base_letter(str(row.get("letter") or ""))
    word = str(row.get("word") or "").strip()
    haraka = str(row.get("haraka") or "").strip()

    if has_game_shape:
        image_path = normalize_asset_path(row.get("imagePath"))
        audio_path = normalize_asset_path(row.get("audioPath"))
        letter_audio_path = normalize_asset_path(row.get("letterAudioPath"))
        picture_audio_path = normalize_asset_path(row.get("pictureAudioPath"))
    else:
        image_path = normalize_asset_path(row.get("imageAsset"))
        combined_audio = normalize_asset_path(row.get("combinedAudio"))
        name_audio = normalize_asset_path(row.get("nameAudio"))
        second_audio = normalize_asset_path(row.get("secondAudio"))

        audio_path = combined_audio or second_audio
        letter_audio_path = name_audio or combined_audio
        picture_audio_path = combined_audio or second_audio

    return {
        "id": item_id,
        "letter": letter,
        "word": word,
        "haraka": haraka,
        "imagePath": image_path,
        "audioPath": audio_path,
        "letterAudioPath": letter_audio_path,
        "pictureAudioPath": picture_audio_path,
    }


def build_game_items_json(source_path: str, output_path: str) -> None:
    src = Path(source_path)
    if not src.exists():
        raise FileNotFoundError(
            f"لم يتم العثور على ملف المصدر: {src.resolve()}\n"
            "مرّر المسار الصحيح لملف JSON أو data.js القديم."
        )

    out = Path(output_path)
    out.parent.mkdir(parents=True, exist_ok=True)

    records = load_source_records(src)
    unified_items = []
    seen_ids: set[str] = set()

    for row in records:
        item = convert_record_to_unified_item(row)
        if not item["id"] or not item["word"]:
            print(f"[تحذير] تم تجاهل عنصر ناقص المعرّف أو الكلمة: {row}")
            continue
        if item["id"] in seen_ids:
            print(f"[تحذير] معرّف مكرر تم تجاوزه: {item['id']}")
            continue
        if not item["imagePath"] or not item["audioPath"]:
            print(
                f"[تنبيه] مسار ناقص للعنصر '{item['id']}': "
                f"imagePath='{item['imagePath']}', audioPath='{item['audioPath']}'"
            )

        seen_ids.add(item["id"])
        unified_items.append(item)

    out.write_text(
        json.dumps(unified_items, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )
    print(f"[تم] إنشاء {out} بنجاح بعدد {len(unified_items)} عنصراً.")


if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("الاستخدام: python generate_game_items.py <مسار_ملف_المصدر> [مسار_الإخراج]")
        sys.exit(1)

    source_arg = sys.argv[1]
    output_arg = sys.argv[2] if len(sys.argv) > 2 else "assets/data/game_items.json"
    build_game_items_json(source_arg, output_arg)