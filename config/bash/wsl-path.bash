# WSL では Windows 側の PATH（/mnt/c/...）が大量に入り、コマンドの検索などが遅くなる。
# 必要なものだけ残す。Windows のコマンドを追加で使いたいときは case にフォルダを足す（小文字で書く）。
if [[ -n $WSL_DISTRO_NAME ]]; then
  __wsl_path_trim() {
    local p kept="" IFS=:
    for p in $PATH; do
      case ${p,,} in
        /mnt/*/windows | /mnt/*/windows/system32 | /mnt/*/windowspowershell/v1.0/ | */"microsoft vs code/bin")
          kept+="${kept:+:}$p" ;;
        /mnt/*) ;;
        *) kept+="${kept:+:}$p" ;;
      esac
    done
    PATH=$kept
  }
  __wsl_path_trim
  unset -f __wsl_path_trim
fi
