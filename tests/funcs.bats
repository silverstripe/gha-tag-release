bats_require_minimum_version 1.7.0

setup() {
    # GitHub Actions runs bash steps with -o pipefail
    set -o pipefail
    source "$BATS_TEST_DIRNAME/../funcs.sh"
}

# latest_tag

@test "latest_tag returns the highest stable tag" {
    echo '[{"ref":"refs/tags/1.2.0"},{"ref":"refs/tags/1.2.10"},{"ref":"refs/tags/1.2.9"},{"ref":"refs/tags/1.2.11-beta1"},{"ref":"refs/tags/1.2.3-rc1"}]' > "$BATS_TEST_TMPDIR/refs.json"
    run latest_tag "$BATS_TEST_TMPDIR/refs.json"
    [ "$status" -eq 0 ]
    [ "$output" = "1.2.10" ]
}

@test "latest_tag is empty and non-zero when there are only pre-release tags" {
    echo '[{"ref":"refs/tags/1.2.0-beta1"}]' > "$BATS_TEST_TMPDIR/refs.json"
    run latest_tag "$BATS_TEST_TMPDIR/refs.json"
    [ "$status" -eq 1 ]
    [ "$output" = "" ]
}

@test "latest_tag is empty and non-zero when there are no tags" {
    echo '[]' > "$BATS_TEST_TMPDIR/refs.json"
    run latest_tag "$BATS_TEST_TMPDIR/refs.json"
    [ "$status" -eq 1 ]
    [ "$output" = "" ]
}

@test "latest_tag fails on invalid JSON" {
    echo 'not json' > "$BATS_TEST_TMPDIR/refs.json"
    run --separate-stderr latest_tag "$BATS_TEST_TMPDIR/refs.json"
    [ "$status" -ne 0 ]
    [ "$output" = "" ]
}

# has_things_to_release

@test "has_things_to_release is 0 for only Merge, MNT and DOC commits" {
    printf 'MNT Update CI\nDOC Fix typo\nMerge pull request #12 from creative-commoners/pulls/1.2/foo\n' > "$BATS_TEST_TMPDIR/commits.txt"
    run has_things_to_release "$BATS_TEST_TMPDIR/commits.txt"
    [ "$status" -eq 0 ]
    [ "$output" = "0" ]
}

@test "has_things_to_release is 1 when there is a relevant commit" {
    printf 'MNT Update CI\nFIX Do not crash on empty input\n' > "$BATS_TEST_TMPDIR/commits.txt"
    run has_things_to_release "$BATS_TEST_TMPDIR/commits.txt"
    [ "$status" -eq 0 ]
    [ "$output" = "1" ]
}

@test "has_things_to_release strips bullets and ignores blank lines" {
    printf '* MNT Update CI\n- DOC Fix typo\n\n   \n' > "$BATS_TEST_TMPDIR/commits.txt"
    run has_things_to_release "$BATS_TEST_TMPDIR/commits.txt"
    [ "$status" -eq 0 ]
    [ "$output" = "0" ]
}

@test "has_things_to_release finds a relevant commit after a bullet" {
    printf '* ENH Add a thing\n' > "$BATS_TEST_TMPDIR/commits.txt"
    run has_things_to_release "$BATS_TEST_TMPDIR/commits.txt"
    [ "$status" -eq 0 ]
    [ "$output" = "1" ]
}

@test "has_things_to_release reads a last line without a newline" {
    printf 'MNT Update CI\nFIX Last line' > "$BATS_TEST_TMPDIR/commits.txt"
    run has_things_to_release "$BATS_TEST_TMPDIR/commits.txt"
    [ "$status" -eq 0 ]
    [ "$output" = "1" ]
}

@test "has_things_to_release is 0 for an empty file" {
    : > "$BATS_TEST_TMPDIR/commits.txt"
    run has_things_to_release "$BATS_TEST_TMPDIR/commits.txt"
    [ "$status" -eq 0 ]
    [ "$output" = "0" ]
}
