import os
import shutil


def separate_unmatched_pngs(folder_path):
  # تحديد مسار مجلد الوجه لتخزين الصور غير المطابقة
  output_folder = os.path.join(
      folder_path, "assets", "images", "letters", "Unmatched_PNGs"
  )

  # الحصول على قائمة بجميع الملفات في المجلد الرئيسي
  if not os.path.exists(folder_path):
    print("مسار المجلد غير موجود!")
    return

  files = os.listdir(folder_path)

  # استخراج الأسماء الأساسية بدون الامتداد
  jfif_names = set()
  png_files = {}

  for f in files:
    name, ext = os.path.splitext(f)
    ext_lower = ext.lower()

    if ext_lower in [".jfif", ".jpeg", ".jpg"]:
      jfif_names.add(name)
    elif ext_lower == ".png":
      png_files[name] = f

  # تحديد ملفات الـ PNG التي ليس لها نظير jfif
  unmatched_pngs = {
      name: fname for name, fname in png_files.items() if name not in jfif_names
  }

  if not unmatched_pngs:
    print("لا توجد ملفات PNG بدون ملفات jfif مطابقة.")
    return

  # إنتاج المجلد الجديد إذا لم يكن موجوداً
  os.makedirs(output_folder, exist_ok=True)

  # نسخ الملفات إلى المجلد الجديد
  copied_count = 0
  for name, fname in unmatched_pngs.items():
    src_path = os.path.join(folder_path, fname)
    dst_path = os.path.join(output_folder, fname)
    shutil.copy2(src_path, dst_path)
    print(f"تم نسخ: {fname}")
    copied_count += 1

  print(
      f"\nتم الانتهاء بنجاح! تم نسخ {copied_count} ملف إلى المجلد:"
      f" {output_folder}"
  )


# حدد مسار المجلد الذي يحتوي على الملفات (استبدل المسار أدناه بمسارك الحقيقي)
target_folder = r"C:\Users\h\Desktop\arabic_letters_game\assets\images\letters"

# تشغيل الدالة
separate_unmatched_pngs(target_folder)