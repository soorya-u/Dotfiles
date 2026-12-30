# NVM

source_files=(
  "$NVM_DIR/nvm.sh" # nvm loader
  "$NVM_DIR/bash_completion" # nvm bash_completion
  "$HOME/.antigen/antigen.zsh" # antigen.zsh
  "$HOME/.cargo/env" # Rust
  "$HOME/.sdkman/bin/sdkman-init.sh" # sdkman - Java Version Manager
  "$HOME/.bun/_bun"
)

for s in "${source_files[@]}"; do
  [ -s "$s" ] && . "$s"
done

# Directory Colors
[ -s ~/.dircolors ] && eval $(dircolors -b ~/.dircolors) || eval $(dircolors -b)

# Starship
command -v starship >/dev/null 2>&1 && eval "$(starship init zsh)"

# gh account for the prompt, read from hosts.yml so no process is started
_prompt_gh_user() {
  unset PROMPT_GH_USER
  local dir=$PWD
  while [[ ! -e $dir/.git ]]; do
    [[ $dir == / ]] && return 0
    dir=${dir:h}
  done

  local hosts_file=${GH_CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/gh}/hosts.yml
  [[ -r $hosts_file ]] || return 0

  local line in_github=
  while IFS= read -r line; do
    if [[ $line == [^[:space:]]* ]]; then
      in_github=
      [[ $line == github.com: ]] && in_github=1
    elif [[ -n $in_github && $line == "    user: "* ]]; then
      export PROMPT_GH_USER=${line#"    user: "}
      return 0
    fi
  done < $hosts_file
}
autoload -Uz add-zsh-hook && add-zsh-hook precmd _prompt_gh_user
command -v mise >/dev/null 2>&1 && eval "$(mise activate zsh)"
command -v keychain >/dev/null 2>&1 && eval "$(keychain --eval --quiet --agents ssh ~/.ssh/github/id_*)"
