#!../bats/bats

setup() {
    load ../wick-test-base

    for file in "$WICK_DIR/lib/"wick-*; do
        . "$file"
    done

    export TMPDIR=$BATS_TMPDIR
    LOG="$BATS_TMPDIR/wick-get-url.$$"
    rm -f "$LOG".*
}

teardown() {
    rm -f "$LOG".*
}

# Fakes save their arguments, stdin and the wget configuration.
curl() {
    printf '%s\n' "$@" > "$LOG.args"

    if [[ " $* " == *" --config - "* ]]; then
        cat > "$LOG.stdin"
    fi

    return "${FAKE_RESULT-0}"
}

wget() {
    printf '%s\n' "$@" > "$LOG.args"

    if [[ -n "${WGETRC-}" ]]; then
        cat "$WGETRC" > "$LOG.wgetrc"
        ls -ld "${WGETRC%/*}" > "$LOG.mode"
        echo "$WGETRC" > "$LOG.name"
    fi

    return "${FAKE_RESULT-0}"
}

only-wget() {
    wickCommandExists() {
        [[ "$1" == wget ]]
    }
}

only-curl() {
    wickCommandExists() {
        [[ "$1" == curl ]]
    }
}

@test "lib/wick-get-url: curl - no credentials" {
    only-curl
    wickGetUrl http://example.com/ /tmp/out --timeout=5
    [ "$(tr '\n' ' ' < "$LOG.args")" == "-L -f -S -s -m 5 -o /tmp/out http://example.com/ " ]
    [ ! -e "$LOG.stdin" ]
}

@test "lib/wick-get-url: curl - credentials are not arguments" {
    only-curl
    wickGetUrl http://example.com/ --username=me --password='se"cr\et $x'
    [ "$(grep -c 'cr' "$LOG.args")" -eq 0 ]
    [ "$(cat "$LOG.stdin")" == 'user = "me:se\"cr\\et $x"' ]
}

@test "lib/wick-get-url: curl - credentials with a newline" {
    only-curl
    run wickGetUrl http://example.com/ --username=me --password=$'a\noutput = /etc/passwd'
    [ "$status" -eq 1 ]
    [ ! -e "$LOG.args" ]
}

@test "lib/wick-get-url: curl - failure with credentials" {
    only-curl
    FAKE_RESULT=22
    run wickGetUrl http://example.com/ --username=me --password=secret
    [ "$status" -eq 22 ]
}

@test "lib/wick-get-url: wget - no credentials" {
    only-wget
    wickGetUrl http://example.com/ /tmp/out --timeout=5
    [ "$(tr '\n' ' ' < "$LOG.args")" == "--quiet --timeout 5 -O /tmp/out http://example.com/ " ]
}

@test "lib/wick-get-url: wget - writes to stdout" {
    only-wget
    wickGetUrl http://example.com/
    [ "$(tr '\n' ' ' < "$LOG.args")" == "--quiet -O - http://example.com/ " ]
}

@test "lib/wick-get-url: wget - credentials are not arguments" {
    only-wget
    echo "timeout = 9" > "$LOG.original"
    WGETRC="$LOG.original" wickGetUrl http://example.com/ --username=me --password='se"cr\et $x'
    [ "$(grep -c 'cr' "$LOG.args")" -eq 0 ]
    grep -q '^timeout = 9$' "$LOG.wgetrc"
    grep -q '^user = me$' "$LOG.wgetrc"
    grep -qF 'password = se"cr\et $x' "$LOG.wgetrc"
    [[ "$(cat "$LOG.mode")" == drwx------* ]]
    [ ! -e "$(cat "$LOG.name")" ]
}

@test "lib/wick-get-url: wget - failure with credentials" {
    only-wget
    FAKE_RESULT=8
    run wickGetUrl http://example.com/ --username=me --password=secret
    [ "$status" -eq 8 ]
    [ ! -e "$(cat "$LOG.name")" ]
}

@test "lib/wick-get-url: neither curl nor wget" {
    wickCommandExists() {
        return 1
    }
    run wickGetUrl http://example.com/
    [ "$status" -eq 1 ]
}
