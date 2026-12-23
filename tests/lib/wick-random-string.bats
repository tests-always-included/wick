#!../bats/bats

setup() {
    load ../wick-test-base
    . "$WICK_DIR/lib/wick-array-join"
    . "$WICK_DIR/lib/wick-error"
    . "$WICK_DIR/lib/wick-indirect"
    . "$WICK_DIR/lib/wick-log"
    . "$WICK_DIR/lib/wick-prefix-lines"
    . "$WICK_DIR/lib/wick-random-string"
}

@test "lib/wick-random-string: right length" {
    local OUT
    wickRandomString OUT
    [ "${#OUT}" -eq 1 ]
    wickRandomString OUT 20
    [ "${#OUT}" -eq 20 ]
    wickRandomString OUT 10
    [ "${#OUT}" -eq 10 ]
}

@test "lib/wick-random-string: randomized" {
    local ONE TWO
    wickRandomString ONE 20
    wickRandomString TWO 20
    [ "$ONE" != "$TWO" ]
}

@test "lib/wick-random-string: right characters" {
    local OUT
    wickRandomString OUT 10 A
    [ "$OUT" == "AAAAAAAAAA" ]
    wickRandomString OUT 30 ABC
    OUT=${OUT//A}
    OUT=${OUT//B}
    OUT=${OUT//C}
    [ "$OUT" == "" ]
}

@test "lib/wick-random-string: not predictable from the seed of RANDOM" {
    local ONE TWO
    RANDOM=1
    wickRandomString ONE 20
    RANDOM=1
    wickRandomString TWO 20
    [ "$ONE" != "$TWO" ]
}

@test "lib/wick-random-string: special characters" {
    local OUT
    wickRandomString OUT 5 '*'
    [ "$OUT" == "*****" ]
    wickRandomString OUT 5 '"'
    [ "$OUT" == '"""""' ]
}

@test "lib/wick-random-string: strict mode" {
    local OUT
    IFS=$'\n\t'
    wickRandomString OUT 300
    [ "${#OUT}" -eq 300 ]
    [ "$IFS" == $'\n\t' ]
}

@test "lib/wick-random-string: invalid length" {
    local OUT
    run wickRandomString OUT '1}; echo injected; : {1'
    [ "$status" -eq 1 ]
    [[ "$output" == "ERROR: Invalid length"* ]]
}

@test "lib/wick-random-string: no random numbers" {
    local OUT
    od() {
        return 1
    }
    run wickRandomString OUT 10
    [ "$status" -eq 1 ]
}
