# Offthekeys for Android

**Freedom from your keyboard.**

This is the Android version of Offthekeys. It is a build of [Dictate Keyboard](https://github.com/DevEmperor/DictateKeyboard) by DevEmperor, with a different name, icon and application ID. The paid Dictate Cloud provider is disabled in the registry, settings routes and network layer. Existing backups containing its wallet cannot activate it. Other upstream providers remain available. The keyboard and transcription features come from upstream.

[Download the APK](https://sejerlaenner.tech/tools/offthekeys) · [Windows version](https://github.com/igoingtodevx/offthekeys-windows)

## Install

The distributed APK is for ARM64 phones running Android 8 (API 26) or newer. Android may ask you to allow installation from your browser or file manager. Enable the keyboard in Android's input settings. You can choose your own transcription provider, a self-hosted server or supported on-device models. The floating dictation button is optional and requires Android accessibility access.

The package ID is `tech.sejerlaenner.offthekeys`; it can coexist with the original Dictate Keyboard. Android only accepts updates signed with the same signing key. Back up settings before switching apps. Backups can contain private text and API keys: do not share them.

## Source and build

Rather than duplicating the entire upstream repository, this repository pins its source at:

- Dictate Keyboard v6.4.0
- Commit `f77871bd97b9441b3315a1abe4ce22986937923a`
- [Exact changes](patches/offthekeys-6.4.0.patch) and [modified file list](patches/modified-files.txt)

To obtain the complete modified source, run:

```bash
./build.sh --prepare-only
```

The current source version is 6.4.0-offthekeys.1 (version code 143). The previous signed APK remains the stable download until the new build is tested on a device.

For a local ARM64 build, install JDK 21, the Android SDK command-line tools, Git, Python, zip and the upstream native build prerequisites. Set `ANDROID_HOME`, accept the SDK licences, then run:

```bash
./build.sh --unsigned
```

The script verifies the upstream commit, applies the patch, builds the native libraries and Gradle app, and writes an unsigned, aligned APK to `dist/`. For regression testing in the prepared source tree, run `./gradlew :lib:dictate-core:test :app:testDebugUnitTest`. A successful build and unit tests do not replace a real-device installation and dictation test.

Sign it with your own Android signing key using the SDK's `apksigner` tool. Never commit signing material. A self-built APK cannot update an installation signed by the project maintainer.

## Privacy

The app processes speech on-device or sends it to the provider you select. Provider retention policies apply to cloud transcription. Dictation history is on by default in upstream; recording storage is off by default, with exceptions for failed recordings. Android backups and manually exported backups have separate data handling. The optional accessibility service can read the focused field to insert text or apply an explicitly requested rewrite. Some upstream features download models and dictionaries from third-party hosts.

See [SECURITY.md](SECURITY.md) for reporting and boundaries. This fork has not had an independent Android security audit.

## Licence

Apache-2.0. See [LICENSE](LICENSE), [NOTICE](NOTICE) and [upstream notices](UPSTREAM-NOTICE). Dictate Keyboard itself is based on FlorisBoard. Offthekeys is an independent build, not an official release of either original project.
