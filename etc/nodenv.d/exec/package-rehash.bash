# shellcheck shell=bash

# npm 7+ no longer runs global package hooks, so when npm is about to install
# or remove global packages, run it through a wrapper that rehashes afterwards.

[ "$NODENV_COMMAND" = npm ] || return 0

npm_changes_globals() {
  local arg previous="" global="" changes=""

  case "${npm_config_global-}${NPM_CONFIG_GLOBAL-}" in *true*) global=1 ;; esac
  case "${npm_config_location-}${NPM_CONFIG_LOCATION-}" in *global*) global=1 ;; esac

  for arg; do
    case "$arg" in
      -g | --global | --global=true | --location=global) global=1 ;;
      global) [ "$previous" != --location ] || global=1 ;;
      i | in | ins | inst | insta | instal | install | isnt | isnta | isntal | isntall | add | \
        un | uninstall | unlink | remove | rm | r | \
        up | update | upgrade | udpate | \
        link | ln)
        changes=1
        ;;
    esac
    previous="$arg"
  done

  [ -n "$global" ] && [ -n "$changes" ]
}

if npm_changes_globals "$@"; then
  export NODENV_PACKAGE_REHASH_NPM="$NODENV_COMMAND_PATH"
  package_rehash_hook="$(readlink -f "${BASH_SOURCE[0]}" 2>/dev/null || echo "${BASH_SOURCE[0]}")"
  NODENV_COMMAND_PATH="${package_rehash_hook%/etc/nodenv.d/exec/*}/libexec/npm-with-rehash"
  unset package_rehash_hook
fi

unset -f npm_changes_globals
