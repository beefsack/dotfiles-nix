{
  config,
  lib,
  pkgs,
  ...
}:

{
  programs.vscode = {
    enable = true;
    profiles.default = {
      extensions =
        with pkgs.vscode-extensions;
        [
          dart-code.flutter
          dracula-theme.theme-dracula
          golang.go
          jnoortheen.nix-ide
          ms-azuretools.vscode-docker
          nefrob.vscode-just-syntax
          rust-lang.rust-analyzer
          tamasfe.even-better-toml
          vscodevim.vim
          yzane.markdown-pdf
        ]
        ++ [
          (pkgs.vscode-utils.extensionFromVscodeMarketplace {
            name = "devenv";
            publisher = "datakurre";
            version = "0.6.0";
            sha256 = "sha256-GyDiPwC7WKxQNDfa96AW3RUKV9w0FsfAiuvxjr9B3UU=";
          })
          (pkgs.vscode-utils.extensionFromVscodeMarketplace {
            name = "opencode";
            publisher = "sst-dev";
            version = "0.0.13";
            sha256 = "sha256-6adXUaoh/OP5yYItH3GAQ7GpupfmTGaxkKP6hYUMYNQ=";
          })
        ];
      userSettings = {
        "telemetry.telemetryLevel" = "off";
        "workbench.startupEditor" = "none";
        "workbench.colorTheme" = "Dracula Theme";
        "vim.useSystemClipboard" = true;
        "window.titleBarStyle" = "custom";
        "editor.fontFamily" = "SauceCodePro Nerd Font Mono";
        "editor.fontWeight" = 500;
        "editor.fontSize" = 16;
        "editor.rulers" = [ 80 ];
        "vim.handleKeys" = {
          "<C-p>" = false;
        };
        "[rust]" = {
          "editor.rulers" = [ 120 ];
          "editor.formatOnSave" = true;
        };
        "update.mode" = "none";
        # nixpkgs patchelf corrupts the bundled vsce-sign binary, breaking
        # signature checks and blocking all extension installs/updates
        "extensions.verifySignature" = false;
        "[dart]" = {
          "editor.formatOnSave" = true;
          "editor.formatOnType" = true;
          "editor.selectionHighlight" = false;
        };
        "rust-analyzer.check.command" = "clippy";
        "markdown-pdf.executablePath" = lib.getExe config.programs.chromium.package;
        "terminal.integrated.enableKittyKeyboardProtocol" = false;
        "terminal.integrated.gpuAcceleration" = "off";
        "git.blame.editorDecoration.enabled" = true;
      };
    };
  };
}
