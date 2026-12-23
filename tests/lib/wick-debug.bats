#!../bats/bats

setup() {
    load ../wick-test-base

    for file in "$WICK_DIR/lib/"wick-*; do
        . "$file"
    done
}

pony() {
    wickDebug "message"
}

@test "lib/wick-debug: disabled" {
    DEBUG=
    run pony
    [ "$output" == "" ]
}

@test "lib/wick-debug: everything" {
    DEBUG=true
    run pony
    [ "$output" == "DEBUG: message" ]
}

@test "lib/wick-debug: list of functions" {
    # Limited because this was an endless loop.
    ulimit -S -t 5
    DEBUG="rainbow pony unicorn"
    run pony
    [ "$output" == "DEBUG: message" ]
    DEBUG="rainbow unicorn"
    run pony
    [ "$output" == "" ]
}
