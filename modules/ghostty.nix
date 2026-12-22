{ pkgs, ... }:
{
  # 既定の linkApps は .app を /nix/store への symlink として置くだけで、Spotlight は
  # symlink 先を辿らないため Ghostty.app がインデックスされない。実体コピーに切り替えて
  # Spotlight と Launchpad から起動できるようにする。両者は同じ
  # ~/Applications/Home Manager Apps/ を使うため linkApps は無効にする。
  targets.darwin.linkApps.enable = false;
  targets.darwin.copyApps.enable = true;

  # macOS 標準ターミナルの代替。キーバインドは普段使いの Windows Terminal に合わせる。
  programs.ghostty = {
    enable = true;
    # pkgs.ghostty は Linux 専用のため、Mac では公式 dmg を再パッケージした ghostty-bin を使う。
    package = pkgs.ghostty-bin;

    settings = {
      # 既定では英字が内蔵 JetBrains Mono、日本語が BIZ UDGothic へ自動フォールバックし、
      # 字形が揃わない。内蔵 JetBrains Mono は名前で指定できず(指定しても解決されず次の
      # 候補が primary に繰り上がる)、日本語だけ差し替えることはできないため、
      # primary も macOS 同梱の Menlo に明示する。
      # Nerd Font のアイコンは Ghostty 内蔵の Symbols Nerd Font から供給されるので、
      # primary を変えても崩れない。
      # Hiragino Sans は等幅ではないが、かな・漢字の送り幅は 1em 固定で、Ghostty は
      # 全角文字を 2 セルに収めるため桁はずれない。
      font-family = [
        "Menlo"
        "Hiragino Sans"
      ];
      font-size = 18;

      # これを有効にしないと Option が特殊文字入力に使われ、alt+... のバインドが効かない。
      macos-option-as-alt = true;

      # 既定の cmd 系バインドは残し、Windows Terminal 相当のバインドを上乗せする。
      # キー名は Ghostty の物理キー名(digit_1, arrow_left など)で指定する。
      keybind = [
        # タブ
        "ctrl+shift+t=new_tab"
        "ctrl+shift+n=new_window"
        # Windows Terminal の Ctrl+Shift+W は分割中ならペインを閉じるため close_surface を割り当てる。
        "ctrl+shift+w=close_surface"
        "ctrl+tab=next_tab"
        "ctrl+shift+tab=previous_tab"
        "ctrl+alt+digit_1=goto_tab:1"
        "ctrl+alt+digit_2=goto_tab:2"
        "ctrl+alt+digit_3=goto_tab:3"
        "ctrl+alt+digit_4=goto_tab:4"
        "ctrl+alt+digit_5=goto_tab:5"
        "ctrl+alt+digit_6=goto_tab:6"
        "ctrl+alt+digit_7=goto_tab:7"
        "ctrl+alt+digit_8=goto_tab:8"
        "ctrl+alt+digit_9=last_tab"

        # 分割(Windows Terminal の Alt+Shift++ / Alt+Shift+- / Alt+Shift+D)
        # equal / semicolon はどちらも物理キー名。`+` の位置が US 配列では equal、
        # JIS 配列では semicolon なので、両方に同じ動作を割り当てる。
        "alt+shift+equal=new_split:right"
        "alt+shift+semicolon=new_split:right"
        "alt+shift+minus=new_split:down"
        "alt+shift+d=new_split:auto"

        # ペイン間の移動
        "alt+arrow_left=goto_split:left"
        "alt+arrow_right=goto_split:right"
        "alt+arrow_up=goto_split:up"
        "alt+arrow_down=goto_split:down"

        # ペインのリサイズ
        # 量はピクセル単位(割合指定はできない)。既定の 10 では遅いため、
        # Windows Terminal に近い速さになるよう 50 にしている。
        "alt+shift+arrow_left=resize_split:left,50"
        "alt+shift+arrow_right=resize_split:right,50"
        "alt+shift+arrow_up=resize_split:up,50"
        "alt+shift+arrow_down=resize_split:down,50"

        # クリップボード
        "ctrl+shift+c=copy_to_clipboard"
        "ctrl+shift+v=paste_from_clipboard"

        # 改行(Claude Code などの入力欄で、送信せずに改行する)
        # ESC + CR(Alt+Enter 相当)を送る。CLI 側が kitty keyboard protocol を有効にして
        # いなくても改行として扱われ、zsh でもコマンドを実行せずに改行が入る。
        # Ghostty 標準の Shift+Enter もそのまま使える。
        "ctrl+shift+enter=text:\\x1b\\r"

        # フォントサイズ
        "ctrl+equal=increase_font_size:1"
        "ctrl+minus=decrease_font_size:1"
        "ctrl+digit_0=reset_font_size"
      ];
    };
  };
}
