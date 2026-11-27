{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.programs.mitos;
  inherit (config.my.constants) username;

  # language servers, debug adapters and formatters are put on the PATH of
  # `ms` only, not on the user's PATH
  tools = with pkgs; [
    # lsp
    bash-language-server
    clang-tools
    jdt-language-server
    just-lsp
    kdePackages.qtdeclarative
    markdown-oxide
    nixd
    python313Packages.python-lsp-server
    typescript-language-server
    vscode-langservers-extracted
    taplo
    # debug adapter
    lldb
    # formatter
    just-formatter
    nixfmt
  ];

  mitos = pkgs.symlinkJoin {
    name = "mitos-wrapped";
    paths = [ pkgs.mitos ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/ms --suffix PATH : ${lib.makeBinPath tools}
    '';
    meta.mainProgram = "ms";
  };
in
{
  options.my.programs.mitos.enable = lib.mkEnableOption "mitos";

  config = lib.mkIf cfg.enable {
    environment.defaultPackages = [ mitos ];

    home-manager.users.${username} = {
      home.sessionVariables = {
        EDITOR = "ms";
        VISUAL = "ms";
      };

      # Mitos has no home-manager module; config.toml and languages.toml live
      # in the repository as plain files
      xdg.configFile."mitos" = {
        source = ../../config/mitos;
        recursive = true;
      };
    };
  };
}
