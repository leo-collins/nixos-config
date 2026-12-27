{ ... }:

# Home manager profile for imperial macbook

{
  imports = [
    ./global
    ./programs/desktop/zen-browser.nix
    ./programs/desktop/alacritty.nix
    ./programs/desktop/iina.nix
    ./programs/desktop/feishin.nix
    ./programs/games/prismlauncher.nix

    # vimtex brings in texlive which is pretty substantial,
    # so we do not add it to neovim/default.nix
    ./programs/cli/neovim/vimtex.nix

    ./programs/cli/beszel-macos.nix
  ];

  nixpkgs.overlays = [
    (final: prev: {
      pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
        (_: pythonPrev: {
          anthropic = pythonPrev.anthropic.overridePythonAttrs (old: {
            disabledTests = (old.disabledTests or [ ]) ++ [
              "test_aiohttp_refused_connection_is_not_a_timeout"
            ];
          });

          fastmcp = pythonPrev.fastmcp.overridePythonAttrs (old: {
            disabledTests = (old.disabledTests or [ ]) ++ [
              "TestOAuthProxyStorage and test_storage_data_structure"
            ];
          });
        })
      ];

      tmuxp = prev.tmuxp.override {
        python3Packages = prev.python3Packages // {
          # NixOS/nixpkgs#603184 works around Darwin socket path differences.
          libtmux = prev.python3Packages.libtmux.overridePythonAttrs (old: {
            disabledTests = (old.disabledTests or [ ]) ++ [
              "test_long_symlinked_tmpdir_is_measured_after_resolving"
              "test_server_context_manager_spares_the_default_socket"
              "test_server_sessions_missing_socket_returns_empty"
              "test_unusable_tmux_tmpdir_falls_back_to_tmp"
              "test_tmux_cmd_timeout_kills_and_reaps_hanging_binary"
            ];
          });
        };
      };
    })
  ];

  programs.zsh.initContent = ''
    eval "$(/opt/homebrew/bin/brew shellenv zsh)"
  '';

  home = {
    username = "lac224";
    homeDirectory = "/Users/lac224";

    sessionPath = [
      "$HOME/.local/bin"
    ];
  };
}
