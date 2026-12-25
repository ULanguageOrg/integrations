# U Compiler — Distribution Package

The selfhosted U compiler: written in U, compiled to native code, zero Python dependency at runtime.

## Binary Sizes

| Target | Size | Notes |
|--------|------|-------|
| Linux x86_64 (`-Os`, stripped) | 6.3 MB | The reference build |
| Linux x86_64 (`-O2`, stripped) | 7.1 MB | Faster compilation |
| macOS universal (arm64 + x86_64) | ~13 MB | Fat binary via lipo |
| Windows x86_64 (MinGW) | ~7 MB | Cross-compiled |
| Cosmopolitan APE (all platforms) | ~13 MB | Single binary, 7 OSes, 2 ISAs |

## What Happens When You Launch It

```
$ ./u2c                    # no arguments → opens browser UI
Listening on http://localhost:9221
Opening browser...
```

The compiler starts a local HTTP server and opens the system browser with:
- **Playground** — write U, see the generated C in real time
- **Transpiler** — paste JavaScript, TypeScript, PHP, or Python and convert to U
- **Package manager** — browse, install, and manage U packages
- **Projects** — create, build, and manage U projects
- **IDE setup** — one-click integration instructions for every editor
- **Documentation** — language reference, stdlib, modifier algebra

With arguments, it works as a normal CLI compiler:

```
$ ./u2c hello.u -o hello.c           # compile to C
$ ./u2c --check hello.u              # lint only
$ ./u2c --lsp                        # start LSP server (for editors)
$ ./u2c init myproject               # scaffold a new project
$ ./u2c install crypto               # install a package
$ ./u2c transpile --from js input.js  # transpile JS to U
```

## IDE Integrations

All integrations ship inside the binary and can be extracted with `u2c --extract-integrations`.

| Editor | Type | Files |
|--------|------|-------|
| **VS Code** | TextMate grammar + LSP | `vscode/u.tmLanguage.json`, `package.json`, snippets |
| **Neovim** | Tree-sitter + LSP | `tree-sitter/grammar.js`, `queries/highlights.scm` |
| **Helix** | Tree-sitter + LSP | Same tree-sitter grammar; add to `languages.toml` |
| **Zed** | Tree-sitter + LSP | Same tree-sitter grammar |
| **Emacs** | Major mode + eglot LSP | `emacs/u-mode.el` |
| **Sublime Text** | Sublime syntax + LSP | `sublime/U.sublime-syntax` |
| **JetBrains** | TextMate bundle + LSP | `jetbrains/` (IntelliJ, WebStorm, etc.) |
| **Vim** | Syntax highlighting | `vim/syntax/u.vim`, `vim/ftdetect/u.vim` |
| **Nano** | Syntax highlighting | `nano/u.nanorc` |
| **GitHub** | Linguist grammar | `github/languages.yml` (submit to github/linguist) |

### LSP (Language Server Protocol)

The compiler binary is itself the language server:

```
u2c --lsp
```

It speaks LSP over stdio. Provides:
- Diagnostics (type errors, undefined variables, modifier violations)
- Go-to-definition
- Hover (type information, doc comments)
- Completions (types, functions, fields, modifiers)

No separate install needed. Every editor with LSP support (VS Code, Neovim, Emacs, Sublime, Helix, Zed, JetBrains) can use it.

## Building

### Native (single platform)

```bash
# Generate the selfhost U source
python3 tools/py2u.py --selfhost -o compiler/compiler_v2.u

# Compile U → C
python3 -c "import sys; sys.path.insert(0,'compiler'); from u2c.cli import main; sys.argv=['u2c','compiler/compiler_v2.u']; main()" > compiler/compiler_v2.c

# Compile C → native binary
gcc -O2 -DPX_SELFHOST -I compiler/u2c/runtime -I /path/to/libtommath \
    -o u2c compiler/compiler_v2.c \
    -ltommath -lm -lz -lpcre2-8 -lsodium
strip u2c
```

### Cosmopolitan APE (all platforms)

```bash
cosmocc -Os -DPX_SELFHOST -I compiler/u2c/runtime \
    -o u2c.com compiler/compiler_v2.c \
    libtommath.a -lm -lz
```

One binary runs on Linux, macOS, Windows, FreeBSD, OpenBSD, NetBSD — x86_64 and aarch64.

### Cross-compilation

```bash
# macOS arm64
aarch64-apple-darwin-gcc -O2 -DPX_SELFHOST ...

# Windows (MinGW)
x86_64-w64-mingw32-gcc -O2 -DPX_SELFHOST ...

# macOS universal
lipo -create u2c-x86_64 u2c-arm64 -output u2c
```

## Dependencies

The binary links against these libraries (all commonly available):

| Library | Purpose | Required? |
|---------|---------|-----------|
| libc | Standard C library | Yes |
| libm | Math (pow, etc.) | Yes |
| zlib | Constant pool decompression | Yes |
| libpcre2 | Regular expressions | Yes |
| libtommath | Arbitrary-precision integers | Yes |
| libsodium | Cryptography (SHA, Ed25519) | Optional (`-DPXR_NO_SODIUM`) |

For a minimal build without crypto: `-DPXR_NO_SODIUM` removes the libsodium dependency.
