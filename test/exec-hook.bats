#!/usr/bin/env bats

load test_helper

# A fake npm that removes the bin for rm, and otherwise "installs" it
create_fake_npm() {
  local bin="$NODENV_ROOT/versions/1.0.0/bin"
  mkdir -p "$bin"
  cat >"$bin/npm" <<SH
#!/usr/bin/env bash
echo "npm \$*"
case " \$* " in
*" rm "*) rm -f "$bin/newcmd" ;;
*) printf '#!/bin/sh\n' >"$bin/newcmd" && chmod +x "$bin/newcmd" ;;
esac
exit "\${FAKE_NPM_STATUS:-0}"
SH
  chmod +x "$bin/npm"
  nodenv rehash
}

setup() {
  create_fake_npm
  export NODENV_VERSION=1.0.0
}

assert_shim() { assert [ -x "$NODENV_ROOT/shims/$1" ]; }
refute_shim() { refute [ -e "$NODENV_ROOT/shims/$1" ]; }

@test "rehashes after a global install" {
  run nodenv exec npm install -g newcmd

  assert_success
  assert_output "npm install -g newcmd"
  assert_shim newcmd
}

@test "rehashes after a global uninstall" {
  nodenv exec npm install -g newcmd
  assert_shim newcmd

  run nodenv exec npm rm --global newcmd

  assert_success
  refute_shim newcmd
}

@test "recognizes other ways of asking for a global install" {
  for args in "i -g" "install --location=global" "install --location global" "add --global=true"; do
    # shellcheck disable=SC2086
    nodenv exec npm $args newcmd
    assert_shim newcmd
    nodenv exec npm rm -g newcmd
  done

  npm_config_global=true run nodenv exec npm install newcmd
  assert_shim newcmd
}

@test "doesn't rehash after a local install" {
  run nodenv exec npm install newcmd

  assert_success
  refute_shim newcmd
}

@test "doesn't rehash for other global commands" {
  run nodenv exec npm ls -g

  assert_success
  assert_output "npm ls -g"
}

@test "keeps npm's exit status, and still rehashes" {
  FAKE_NPM_STATUS=3 run nodenv exec npm install -g newcmd

  assert_failure 3
  assert_shim newcmd
}
