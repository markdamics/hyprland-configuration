# Custom starship plugin (overrides oh-my-zsh's built-in one).
# Colors follow the DankMaterialShell (DMS) theme. DMS writes the current
# palette to ~/.cache/dms/dms-colors.json; whenever that file changes, we
# re-render starship.toml.template into a generated config. Starship reads its
# config on every prompt, so open shells pick up the new colors on the next prompt.

if (( ! $+commands[starship] )); then
  echo '[oh-my-zsh] starship not found, please install it from https://starship.rs'
  return
fi

unset ZSH_THEME

typeset -g _DMS_STARSHIP_TEMPLATE="${0:A:h}/starship.toml.template"
typeset -g _DMS_STARSHIP_COLORS="${XDG_CACHE_HOME:-$HOME/.cache}/dms/dms-colors.json"
typeset -g _DMS_STARSHIP_OUT="${XDG_CACHE_HOME:-$HOME/.cache}/starship/dms-starship.toml"
typeset -g _DMS_STARSHIP_STAMP=""

zmodload -F zsh/stat b:zstat 2>/dev/null

_dms_starship_sync() {
  [[ -r $_DMS_STARSHIP_COLORS && -r $_DMS_STARSHIP_TEMPLATE ]] || return
  (( $+commands[jq] )) || return

  local -a m
  zstat -A m +mtime -- "$_DMS_STARSHIP_COLORS" "$_DMS_STARSHIP_TEMPLATE" 2>/dev/null || return
  local stamp="${m[1]}:${m[2]}"
  [[ $stamp == $_DMS_STARSHIP_STAMP && -s $_DMS_STARSHIP_OUT ]] && return

  # Skip re-rendering if another shell already produced an up-to-date file.
  if [[ -s $_DMS_STARSHIP_OUT && $_DMS_STARSHIP_OUT -nt $_DMS_STARSHIP_COLORS \
        && $_DMS_STARSHIP_OUT -nt $_DMS_STARSHIP_TEMPLATE ]]; then
    _DMS_STARSHIP_STAMP=$stamp
    return
  fi

  mkdir -p "${_DMS_STARSHIP_OUT:h}"
  local tmp="${_DMS_STARSHIP_OUT}.$$"
  if jq -r --rawfile t "$_DMS_STARSHIP_TEMPLATE" '
        (.mode // "dark") as $mode
        | (.colors[$mode] // .colors.dark) as $c
        | reduce ($c | to_entries[]) as $e ($t; gsub("\\{\\{" + $e.key + "\\}\\}"; $e.value))
      ' "$_DMS_STARSHIP_COLORS" >| "$tmp" 2>/dev/null && [[ -s $tmp ]]; then
    mv -f "$tmp" "$_DMS_STARSHIP_OUT"
    _DMS_STARSHIP_STAMP=$stamp
  else
    rm -f "$tmp"
  fi
}

_dms_starship_sync
[[ -s $_DMS_STARSHIP_OUT ]] && export STARSHIP_CONFIG="$_DMS_STARSHIP_OUT"

autoload -Uz add-zsh-hook
add-zsh-hook precmd _dms_starship_sync

eval "$(starship init zsh)"
