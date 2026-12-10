#!/usr/bin/env bats
# editorconfig-checker-disable-file

load test_helper

setup() {
  # four nodes installed
  create_versions 0.8 0.10 0.11 0.12

  # two nodes already have hooks
  stub_hooks_for 0.11
  stub_hooks_for 0.12
}

@test "package-hooks list installed hooks for active node" {
  NODENV_VERSION=0.10 run nodenv package-hooks list

  assert_success
  assert_output - <<-OUTPUT
		0.10
		no hooks installed
	OUTPUT
}

@test "package-hooks lists installed hooks for specified node" {
  run nodenv package-hooks list 0.12

  assert_success
  assert_output - <<-OUTPUT
		0.12
		postinstall
		postuninstall
	OUTPUT
}

@test "package-hooks list installed hooks for all nodes" {
  run nodenv package-hooks list --all

  assert_success
  assert_output - <<-OUTPUT
		0.10
		no hooks installed
		0.11
		postinstall
		postuninstall
		0.12
		postinstall
		postuninstall
		0.8
		no hooks installed
	OUTPUT
}

@test "package-hooks install hooks for active node" {
  NODENV_VERSION=0.10 run nodenv package-hooks install

  assert_success
  refute_package_hooks 0.8
  assert_package_hooks 0.10
  assert_package_hooks 0.11
  assert_package_hooks 0.12
}

@test "package-hooks install hooks for specified node" {
  run nodenv package-hooks install 0.8

  assert_success
  assert_package_hooks 0.8
  refute_package_hooks 0.10
  assert_package_hooks 0.11
  assert_package_hooks 0.12
}

@test "package-hooks install hooks for all nodes" {
  run nodenv package-hooks install --all

  assert_success
  assert_package_hooks 0.8
  assert_package_hooks 0.10
  assert_package_hooks 0.11
  assert_package_hooks 0.12
}

@test "package-hooks uninstall hooks from active node" {
  NODENV_VERSION=0.11 run nodenv package-hooks uninstall

  assert_success
  refute_package_hooks 0.8
  refute_package_hooks 0.10
  refute_package_hooks 0.11
  assert_package_hooks 0.12
}

@test "package-hooks uninstall hooks from specified node" {
  run nodenv package-hooks uninstall 0.11

  assert_success
  refute_package_hooks 0.8
  refute_package_hooks 0.10
  refute_package_hooks 0.11
  assert_package_hooks 0.12
}

@test "package-hooks uninstall hooks from all nodes" {
  run nodenv package-hooks uninstall --all

  assert_success
  refute_package_hooks 0.8
  refute_package_hooks 0.10
  refute_package_hooks 0.11
  refute_package_hooks 0.12
}

@test "package-hooks install warns that npm 7+ doesn't run the hooks" {
  with_npm 0.12 7.0.0

  run nodenv package-hooks install 0.12

  assert_success
  assert_package_hooks 0.12
  assert_line --index 0 "WARNING: npm 7.0.0 (in node 0.12) doesn't run global package hooks,"
  assert_line --partial "issues/32"
}

@test "package-hooks install doesn't warn for npm 6 or missing npm" {
  with_npm 0.10 6.14.18

  run nodenv package-hooks install 0.10 0.12

  assert_success
  assert_package_hooks 0.10
  assert_package_hooks 0.12
  refute_output --partial WARNING
}
