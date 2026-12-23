#!../bats/bats

setup() {
    load ../wick-test-base

    for file in "$WICK_DIR/lib/"wick-*; do
        . "$file"
    done
}

@test "lib/wick-temp-dir: private and removed at exit" {
    # A separate shell because bats has its own EXIT trap.
    run bash -c '
        for file in "$1/lib/"wick-*; do
            . "$file"
        done
        wickStrictMode
        wickTempDir dir
        ls -ld "$dir"
        echo "$dir"
        (
            wickTempDir other
            echo "$other"
        )
    ' - "$WICK_DIR"
    [ "$status" -eq 0 ]
    [[ "${lines[0]}" == drwx------* ]]
    [[ "${lines[1]}" == */wick.???????????????? ]]
    [ ! -e "${lines[1]}" ]
    [[ "${lines[2]}" == */wick.???????????????? ]]
    [ "${lines[1]}" != "${lines[2]}" ]
    [ ! -e "${lines[2]}" ]
}

@test "lib/wick-temp-dir: fails when the directory can not be created" {
    mkdir() {
        return 1
    }

    # Limited because this was an endless loop.
    ulimit -S -t 5
    run wickTempDir dir
    [ "$status" -eq 1 ]
    [[ "$output" == *"Unable to create a temporary directory"* ]]
}
