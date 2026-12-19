# FocusFlow APK – flat upload (no folders)

Upload all files in this zip directly into the root of your GitHub repository.

Files: index.html (your app), package.json, capacitor.config.json, apply-android-config.sh,
focusflow.jks (signing key), icon.png, icon-foreground.png, build-apk.yml (see Step 2).

STEP 1  Repo -> Add file -> Upload files -> drag ALL files from this zip -> Commit changes.
STEP 2  GitHub only runs build files stored at .github/workflows/ so do this once:
        Open build-apk.yml from this zip in Notepad and copy everything.
        On GitHub: Add file -> Create new file -> name: .github/workflows/build-apk.yml
        (if it already exists, open it and click the pencil to replace everything) -> paste -> Commit changes.
STEP 3  Actions tab -> "Build Android APK" runs (5-8 min) -> green tick.
STEP 4  Download FocusFlow.apk from Releases (right side of the Code tab) or from Artifacts at the bottom of the run.

TO UPDATE LATER: replace index.html in the repo (pencil or upload same name) -> Commit -> new APK appears in Releases.
Keep the repository Private (the signing key is inside).
