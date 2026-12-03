# Au10tix Flutter SDK Monorepo

This repository contains all Au10tix Flutter SDK packages and the implementation sample app, managed with [Melos](https://melos.invertase.dev).

## Structure

```
flutter_implementation_example/
├── packages/
│   ├── sdk_core_flutter/   # Core SDK
│   ├── sdk_pfl_flutter/    # Passive Face Liveness
│   ├── sdk_sdc_flutter/    # Smart Document Capture
│   ├── sdk_nfc_flutter/    # NFC
│   └── sdk_vc_flutter/     # Voice Consent
└── sample/                 # Implementation example app
```

## Getting started

Install Melos if you haven't already:

```bash
dart pub global activate melos
```

Bootstrap the workspace (wires local packages):

```bash
melos bootstrap
```

## Common commands

| Command | Description |
|---------|-------------|
| `melos bootstrap` | Install dependencies and link local packages |
| `melos run analyze` | Run `flutter analyze` across all packages |
| `melos run test` | Run tests across all packages |
| `melos run format` | Format all packages |
| `melos run publish:check` | Dry-run pub.dev publish for all SDK packages |

## Publishing

Each package is published independently to [pub.dev](https://pub.dev). Run a dry-run first:

```bash
melos run publish:check
```

Then publish from the relevant package directory:

```bash
cd packages/<package-name>
dart pub publish
```
