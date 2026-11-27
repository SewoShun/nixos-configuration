# Helix をやめ、フォークの Mitos を使う

Helix 本体は開発が止まりがちで、最後のリリースから時間が経っている。Helix から分かれた Mitos は開発が活発で、操作感はほぼ同じまま機能が足されている。そこでエディタを Helix から Mitos（コマンド名 `ms`）に一本化する。

## Considered Options

- **Helix を使い続ける**: 設定は安定しているが、上流の停滞はこの先も続く見込み。
- **Helix と Mitos を併存させる**: 使わないものを残さない方針に反する。戻したくなったら git から戻せる。

## Consequences

- Mitos は nixpkgs になく、バイナリキャッシュもない。flake input のオーバーレイで `pkgs.mitos` を作るため、input を更新するたびに Rust のビルドがローカルで走る。
- home-manager モジュールがないので、設定は `config/mitos/` に素の TOML で置き、ストアにコピーしてリンクする。`:config-open` で開いても編集できず、`:config-migrate` も使えない。変更はリポジトリ側で行って rebuild する。
- catppuccin の `autoEnable` はテーマを当てないので、`config.toml` に `catppuccin_mocha` を直接書く。flavor を変えたときは手で合わせる。
- Zed は Mitos モードを持たないので、`helix_mode` のままにする。
