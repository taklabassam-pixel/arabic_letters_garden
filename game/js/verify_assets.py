import json
import sys
from pathlib import Path


def verify_game_items_assets(json_path: str, project_root: str) -> None:
    json_file = Path(json_path)
    root_dir = Path(project_root)

    if not json_file.exists():
        print(f"[خطأ] ملف JSON غير موجود: {json_file.resolve()}")
        return

    items = json.loads(json_file.read_text(encoding="utf-8"))
    if not isinstance(items, list):
        print("[خطأ] بنية game_items.json يجب أن تكون قائمة عناصر [ ... ].")
        return

    path_fields = ("imagePath", "audioPath", "letterAudioPath", "pictureAudioPath")
    missing_count = 0
    empty_count = 0
    checked_count = 0

    for idx, item in enumerate(items):
        if not isinstance(item, dict):
            continue
        item_id = item.get("id") or f"index_{idx}"

        for field in path_fields:
            raw_path = str(item.get(field) or "").strip()
            if not raw_path:
                empty_count += 1
                print(f"[فارغ] العنصر '{item_id}' -> الحقل '{field}' فارغ.")
                continue

            checked_count += 1
            target_file = root_dir / raw_path
            if not target_file.exists():
                missing_count += 1
                print(
                    f"[مفقود] العنصر '{item_id}' -> {field}: '{raw_path}' "
                    f"(المتوقع عند: {target_file.resolve()})"
                )

    print("\n--- ملخص الفحص ---")
    print(f"إجمالي العناصر: {len(items)}")
    print(f"المسارات المفحوصة: {checked_count}")
    print(f"المسارات الفارغة: {empty_count}")
    print(f"الملفات المفقودة فعلياً: {missing_count}")


if __name__ == "__main__":
    default_json = r"C:\Users\h\Desktop\arabic_letters_garden_v2\assets\data\game_items.json"
    default_root = r"C:\Users\h\Desktop\arabic_letters_garden_v2"

    json_arg = sys.argv[1] if len(sys.argv) > 1 else default_json
    root_arg = sys.argv[2] if len(sys.argv) > 2 else default_root
    verify_game_items_assets(json_arg, root_arg)