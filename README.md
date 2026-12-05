# Sanba iOS (CoreNFC): setup guide for Windows users

You never need a Mac. Your laptop's browser does the setup, **Codemagic** builds the app on a cloud Mac, and **TestFlight** installs it on your iPhone 11.

| What | Cost |
|---|---|
| Apple Developer Program | USD 99 / year (required for NFC) |
| GitHub (stores the code) | Free |
| Codemagic (cloud Mac builds) | Free: 500 build minutes/month (one build takes about 10 minutes) |

**Values used in this project** (change all of them together if Apple says the Bundle ID is taken):
- Bundle ID: `ph.jeric.sanba` appears in `project.yml`, `codemagic.yaml` and the Apple portal
- Codemagic API key name: `Sanba ASC Key`

---

## Phase 0: Accounts (do these first)
1. **Apple Developer Program.** Easiest route: install the **Apple Developer** app on your iPhone, sign in with your Apple ID, tap **Account → Enroll Now**, choose **Individual**, and pay USD 99. Approval usually takes 1–2 days.
2. **GitHub.** Sign up at github.com (free).
3. **Codemagic.** Go to codemagic.io, click **Sign up**, and choose **Sign up with GitHub**.

## Phase 1: Apple setup (after enrollment is approved)
4. **Register the app's ID.** developer.apple.com → Account → **Certificates, IDs & Profiles** → **Identifiers** → **+** → **App IDs** → **App** → Continue.
   - Description: `Sanba`. Bundle ID: **Explicit** → `ph.jeric.sanba`
   - Under Capabilities, tick **NFC Tag Reading** → Continue → Register.
5. **Create the app record.** appstoreconnect.apple.com → **Apps** → **+** → **New App**.
   - Platform iOS, Name `Sanba NFC` (add a word if the name is taken), Primary language English, Bundle ID `ph.jeric.sanba`, SKU `sanba001`, Full access → Create.
   - Open **App Information** and copy the **Apple ID** number (10 digits). You'll need it in step 11.
6. **Create an API key for Codemagic.** App Store Connect → **Users and Access** → **Integrations** → **App Store Connect API** → **Team Keys** → **+**.
   - Name `Codemagic`, Access **App Manager** → Generate.
   - Download the **.p8** file (you can only download it once) and write down the **Issuer ID** and **Key ID**.

## Phase 2: Codemagic signing setup
7. Codemagic → **Settings** → **Integrations** → **Developer Portal** → **Manage keys** → **Add key**.
   - Name: `Sanba ASC Key`. Enter the Issuer ID and Key ID, and upload the .p8 file.
8. Codemagic → **codemagic.yaml settings** → **Code signing identities** → **iOS certificates** → **Generate certificate**.
   - Reference name `sanba_distribution`, type **Apple Distribution**, select `Sanba ASC Key` → Create.
   - Download the file and save the password it shows you somewhere safe. If Codemagic asks, upload that file on the same tab.
9. Back in the Apple portal: **Profiles** → **+** → **App Store Connect** (under Distribution) → Continue.
   - App ID `ph.jeric.sanba` → select the certificate Codemagic just created → name `Sanba App Store` → Generate.
10. Codemagic → **Code signing identities** → **iOS provisioning profiles** → **Fetch profiles**. Tick `Sanba App Store`, give it a reference name, and click **Download selected**. It should show a green tick for a matching certificate.

## Phase 3: Upload the code and build
11. GitHub → **New repository** → name `sanba-ios`, **Private** → Create. On the empty repo page, click **uploading an existing file**, drag in *everything inside* the unzipped `sanba-ios` folder, and click **Commit changes**.
    - Then open `codemagic.yaml` on GitHub, click the ✏️ pencil, replace `0000000000` with your Apple ID number from step 5, and click **Commit changes**.
12. Codemagic → **Add application** → GitHub → `sanba-ios` → Finish. Click **Start new build**, choose workflow **Sanba iOS to TestFlight**, and click **Start new build**.
    - It takes about 10–15 minutes. Green means the app was uploaded to App Store Connect. If it's red, download the log and send it to Claude.

## Phase 4: Install on your iPhone
13. App Store Connect → your app → **TestFlight**. Wait 10–30 minutes for Apple to finish "Processing" the build. Then go to **Internal Testing** → **+** → group name `Me` → add yourself.
14. On your iPhone, install **TestFlight** from the App Store, open the invite email (or the TestFlight app), install **Sanba**, and tap **Scan NFC Tag**.

**Each update after this:** change the code on GitHub, then click **Start new build** in Codemagic. The build number goes up automatically.

---

## What version 1 reads
- Serial number (UID), chip type (NTAG213/215/216 are detected exactly), technology, memory used/total, read-only or writable
- NDEF records: web links, text, vCard, Wi-Fi and other MIME/external types
- History lasts until you close the app (saving it is planned for a later version)

**Limits:** bank cards and most government IDs are protected chips, so iOS shows only basic or no data for them. The iPhone reads from its **top edge**, so hold the tag there and keep it still for about 1 second.
