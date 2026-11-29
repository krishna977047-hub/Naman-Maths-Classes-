# Naman Maths Classes - Flutter App

**Owner / Institute Contact:** +91 78987 84312

## Features Included:
1. **Student Entry & Details Management:** Add, edit, search, and delete students (Name, Class, Batch Timing, Parent Name, WhatsApp Number, Total & Paid Fees).
2. **1-Click Present (P) & Absent (A) Attendance:** Date-wise attendance register saved locally on phone (Offline SQLite database).
3. **Instant WhatsApp Messaging:**
   - **Auto Absent Alert:** Jaise hi aap kisi student ko **A (Absent)** mark karenge, parent ke WhatsApp number par ready-made Absent message ke saath WhatsApp khul jayega.
   - **Direct WhatsApp Button:** Har student ke samne WhatsApp icon se Present/Absent ya Custom message bhejein.
   - **Fee Reminder on WhatsApp:** Pending fees ka automatic reminder message bhejein.
4. **GitHub Actions Auto-APK Builder:** Is folder ko GitHub repository mein upload karte hi `.github/workflows/build_apk.yml` apne aap Android APK build kar dega.

## GitHub se APK Kaise Banayein (Bina Android Studio ke):
1. GitHub par ek nayi repository banayein (e.g. `naman-maths-classes`).
2. Is ZIP ko extract karke saari files (including `.github` folder) GitHub par upload/push karein.
3. GitHub repo ke **Actions** tab mein jayein -> **Build Naman Maths Classes APK** par click karein.
4. Build complete hone par niche **Artifacts** section se `Naman-Maths-Classes-App` APK download karke apne phone mein install karein.
