#!../../../bats/bats

setup() {
    load ../../../wick-test-base

    for file in "$WICK_DIR/lib/"wick-*; do
        . "$file"
    done

    . "$WICK_DIR/formulas/wick-base/functions/wick-make-user"
}

# These fakes make sure nothing is changed on this system.
getent() {
    echo "someone:x:1000:1000::/home/someone:/bin/bash"
}

usermod() {
    echo "usermod $*"
}

useradd() {
    echo "useradd $*"
}

wickMakeGroup() {
    echo "group $*"
}

wickMakeDir() {
    echo "dir $*"
}

@test "formulas/wick-base/functions/wick-make-user: groups for an existing user" {
    run wickMakeUser someone --group=one,two
    [ "$status" -eq 0 ]
    [[ "$output" == *"group one"*"group two"*"usermod -a -G one,two someone"* ]]
}
