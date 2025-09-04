# chkplist

Small command‑line utility to quickly validate Apple Property List (`.plist`) files.
Given a path, it attempts to deserialize the file via `NSPropertyListSerialization`. If parsing fails, it prints a diagnostic and exits with failure; otherwise it exits silently with success.

> [!TIP]
> This tool is intended for use in scripts/CI to ensure plist files are syntactically valid before packaging or release.
>
> However, the diagnostic output is also useful for manually debugging plist files,
> as it provides details that are not surfaced by any of the tools in the Xcode toolchain (e.g., `plutil`).

## Features

- Fast syntactic validation of XML / Binary plists
- Clear non-zero exit on failure (good for automation)
- Minimal Foundation‑only Objective‑C implementation
- No dependencies beyond macOS SDK

## Usage

```bash
chkplist /path/to/file.plist
```

### Example

```bash
chkplist Foo.xcodeproj/project.pbxproj

# Output:
#   | chkplist: parse: {
#   |    NSDebugDescription = "Unexpected character / at line 1";
#   |    kCFPropertyListOldStyleParsingError = "Error Domain=NSCocoaErrorDomain Code=3840 \"Expected terminating '}' for dictionary at line 6591\" UserInfo={NSDebugDescription=Expected terminating '}' for dictionary at line 6591}";
#   | }

```

#### Exit Codes

- `0`: Parsed successfully
- `1`: Usage error or parse failure

### Integration

#### Pre‑commit

```bash
git diff --name-only --cached | grep '\.plist$' | xargs -r chkplist
```

#### CI

```bash
find . -name '*.plist' -print0 | xargs -0 -n1 chkplist
```

## Development

### Build (Command Line)

```bash
# Release
clang -fobjc-arc -framework Foundation -o chkplist main.m

# Debug
clang -fobjc-arc -g -Wall -Wextra -pedantic -framework Foundation -o chkplist main.m
```

### Build (Xcode)

```bash
open chkplist.xcodeproj
```

> [!NOTE]
> Build the default target; the tool appears in `DerivedData` build products.
