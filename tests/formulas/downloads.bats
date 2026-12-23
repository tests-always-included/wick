#!../bats/bats

setup() {
    load ../wick-test-base
}

@test "formulas: downloads use https" {
    # The address for Amazon's instance information does not have https.
    run bash -c 'grep -rnE "^[^#]*wickGetUrl [^#]*http://" "$1/formulas" | grep -v README.md | grep -v 169.254.169.254' - "$WICK_DIR"
    [ "$output" == "" ]
}
