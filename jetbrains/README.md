# U Language — JetBrains IDE Support

JetBrains IDEs (IntelliJ, WebStorm, PyCharm, CLion, etc.) support TextMate bundles natively.

## Installation

1. Open **Settings → Editor → TextMate Bundles**
2. Click **+** and select the `u.tmbundle` directory (this directory)
3. Files with `.u` extension will now have syntax highlighting

The grammar is the same `u.tmLanguage.json` used by VS Code.

## LSP Support

For go-to-definition, diagnostics, and completions, install the LSP plugin:

1. Install the **LSP** plugin from the JetBrains Marketplace
2. Configure it to use `u2c --lsp` as the language server for `.u` files
