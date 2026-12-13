# XcodeGen spec: Codemagic turns this into Sanba.xcodeproj on a cloud Mac.
name: Sanba
options:
  deploymentTarget:
    iOS: "16.0"
settings:
  base:
    SWIFT_VERSION: "5.0"
    MARKETING_VERSION: "1.1.0"
    CURRENT_PROJECT_VERSION: "1"
    VERSIONING_SYSTEM: apple-generic
targets:
  Sanba:
    type: application
    platform: iOS
    sources:
      - path: Sanba
    info:
      path: Config/Info.plist
      properties:
        CFBundleDisplayName: Sanba
        CFBundleShortVersionString: $(MARKETING_VERSION)
        CFBundleVersion: $(CURRENT_PROJECT_VERSION)
        UILaunchScreen: {}
        UISupportedInterfaceOrientations: [UIInterfaceOrientationPortrait]
        UIRequiredDeviceCapabilities: [arm64, nfc]
        ITSAppUsesNonExemptEncryption: false
        NSCameraUsageDescription: Sanba uses the camera to scan QR codes.
        NFCReaderUsageDescription: Sanba uses NFC to read tags, cards and stickers you hold near your iPhone.
        com.apple.developer.nfc.readersession.iso7816.select-identifiers:
          - D2760000850101
    entitlements:
      path: Config/Sanba.entitlements
      properties:
        com.apple.developer.nfc.readersession.formats: [TAG]
    settings:
      base:
        PRODUCT_BUNDLE_IDENTIFIER: ph.jeric.sanba
        TARGETED_DEVICE_FAMILY: "1"
        ASSETCATALOG_COMPILER_APPICON_NAME: AppIcon
        GENERATE_INFOPLIST_FILE: NO
