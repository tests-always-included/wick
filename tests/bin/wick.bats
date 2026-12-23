#!../bats/bats
#
# Runs wick with a role and formulas that only write messages.

setup() {
    load ../wick-test-base
    PROJECT="$BATS_TMPDIR/wick-test.$$/it's \$(a) project"
    mkdir -p "$PROJECT/roles" "$PROJECT/formulas/first/explorers" "$PROJECT/formulas/second/functions"
    cp -R "$WICK_DIR/bin" "$WICK_DIR/lib" "$PROJECT/"
    cd "$PROJECT"

    cat > roles/test <<'EOF'
#!/usr/bin/env bash
wickFormula first --password="top \$secret" "two words"
EOF
    cat > formulas/first/depends <<'EOF'
#!/usr/bin/env bash
wickFormula second
printf 'depends: %s\n' "${2-}"
EOF
    cat > formulas/first/run <<'EOF'
#!/usr/bin/env bash
wickGetOption password password "$@"
wickGetArgument words 0 "$@"
[[ "$password" == 'top $secret' ]] && echo "password works"
echo "words: $words"
secondFunction
wickExplorer value first good
echo "explorer: $value"
EOF
    cat > formulas/first/explorers/good <<'EOF'
#!/usr/bin/env bash
echo "explored"
EOF
    cat > formulas/second/run <<'EOF'
#!/usr/bin/env bash
echo "second"
EOF
    cat > formulas/second/functions/second-function <<'EOF'
#!/usr/bin/env bash
secondFunction() {
    echo "function works"
}
EOF
}

teardown() {
    cd /
    rm -rf "$BATS_TMPDIR/wick-test.$$"
}

@test "bin/wick: help" {
    run bin/wick
    [ "$status" -eq 0 ]
    [[ "$output" == *"Execute the formulas for a given role"* ]]
}

@test "bin/wick: unknown command" {
    run bin/wick unknown
    [ "$status" -eq 1 ]
}

@test "bin/wick: run a role" {
    run bin/wick run test
    [ "$status" -eq 0 ]
    [[ "$output" == *"depends: two words"*"second"*"password works"*"words: two words"*"function works"*"explorer: explored"*"Done."* ]]
}

@test "bin/wick: arguments are not shown" {
    run bin/wick run test --token=hidden
    [ "$status" -eq 0 ]
    [[ "$output" == *"Order of formulas to execute [2]: first"* ]]
    [[ "$output" != *secret* ]]
    [[ "$output" != *hidden* ]]
}

@test "bin/wick: a failing formula" {
    echo 'false' >> formulas/second/run
    run bin/wick run test
    [ "$status" -ne 0 ]
    [[ "$output" == *"Formula failure: second"* ]]
    [[ "$output" != *"password works"* ]]
}

@test "bin/wick: a failing explorer fails every time" {
    echo 'exit 3' >> formulas/first/explorers/good
    run bash -c '
        for file in lib/wick-* bin/wick-*; do
            case "$file" in
                bin/wick-help|bin/wick-run) ;;
                *) . "$file" ;;
            esac
        done
        WICK_ROOT=$PWD
        wickKvInit
        wickExplorer value first good || echo "failed first"
        wickExplorer value first good || echo "failed second"
    '
    [[ "$output" == *"failed first"*"failed second"* ]]
}
