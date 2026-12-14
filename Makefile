.PHONY: dev prod clean gen watch get build-aab build-apk build-ipa build-release

# # Run

dev:

	flutter run 
	

# ---------- Build: release ----------
# เลข version มาจาก pubspec.yaml (ตอนนี้ version: 1.0.0+2)
# ⚠️ Play Store / App Store ไม่รับ build number ซ้ำของเดิม ต้องบวก +1 ทุกครั้ง
#    ที่อัปโหลด — แก้ใน pubspec.yaml หรือ override ชั่วคราวตอนสั่ง build:
#      make build-aab BUILD_NAME=1.0.1 BUILD_NUMBER=3
BUILD_ARGS = $(if $(BUILD_NAME),--build-name=$(BUILD_NAME)) \
             $(if $(BUILD_NUMBER),--build-number=$(BUILD_NUMBER))

# Play Store รับเฉพาะ .aab เท่านั้น (ไม่รับ .apk แล้ว)
# ต้องมี android/key.properties + keystore ครบ ไม่งั้น build ไม่ผ่าน
build-aab:
	flutter build appbundle --release $(BUILD_ARGS)
	@echo "ไฟล์อยู่ที่ build/app/outputs/bundle/release/app-release.aab"

# .apk ไว้ติดตั้งลงเครื่องตรงๆ ให้คนทดสอบ — อัปขึ้น Play Store ไม่ได้
build-apk:
	flutter build apk --release $(BUILD_ARGS)
	@echo "ไฟล์อยู่ที่ build/app/outputs/flutter-apk/app-release.apk"

# App Store — ได้ .ipa พร้อมอัปผ่าน Transporter หรือ Xcode Organizer
# ⚠️ ต้องรันบน macOS ที่มี Xcode และตั้ง signing (team/provisioning) เรียบร้อยแล้ว
build-ipa:
	flutter build ipa --release $(BUILD_ARGS)
	@echo "ไฟล์อยู่ที่ build/ios/ipa/"

# build ทั้ง 2 store รวดเดียว (Android ก่อน เพราะพังบ่อยกว่าและรู้ผลเร็วกว่า)
build-release: build-aab build-ipa


# Code Generation
gen:
	dart run build_runner build --delete-conflicting-outputs

watch:
	dart run build_runner watch --delete-conflicting-outputs

# Clean
clean:
	flutter clean
	flutter pub get

# Install
get:
	flutter pub get