@test "shlib::ui_spinner handles command with multiple arguments" {
    local tmpfile
    tmpfile=$(mktemp)
    shlib::ui_spinner "Testing" bash -c "echo one two three > '$tmpfile'"
    run cat "$tmpfile"
    [[ "$output" == "one two three" ]]
    rm -f "$tmpfile"
}

@test "shlib::ui_spinner passes arguments to command" {
    local tmpfile
    tmpfile=$(mktemp)
    shlib::ui_spinner "Writing" bash -c "echo 'hello' > '$tmpfile'"
    run cat "$tmpfile"
    [[ "$output" == "hello" ]]
    rm -f "$tmpfile"
}

@test "shlib::ui_spinner returns command exit code on failure" {
    run shlib::ui_spinner "Testing" false
    [[ "$status" -eq 1 ]]
}

@test "shlib::ui_spinner returns command exit code on success" {
    run shlib::ui_spinner "Testing" true
    [[ "$status" -eq 0 ]]
}

@test "shlib::ui_spinner runs command successfully" {
    run shlib::ui_spinner "Testing" sleep 0.2
    [[ "$status" -eq 0 ]]
}

@test "shlib::ui_spinner with command that writes to stderr" {
    run shlib::ui_spinner "Testing" bash -c 'echo stderr_output >&2; exit 0'
    [[ "$status" -eq 0 ]]
}

@test "shlib::ui_spinner hides and restores cursor on success" {
    run shlib::ui_spinner "Testing" sleep 0.2
    [[ "$status" -eq 0 ]]
    [[ "$output" == *$'\033[?25l'* ]]
    [[ "$output" == *$'\033[?25h'* ]]
    [[ "$output" == *"Testing"* ]]
}

@test "shlib::ui_spinner restores cursor on failure" {
    run shlib::ui_spinner "Testing" false
    [[ "$status" -eq 1 ]]
    [[ "$output" == *$'\033[?25h'* ]]
}

@test "shlib::ui_spinner preserves command stdout" {
    run shlib::ui_spinner "Testing" echo hello
    [[ "$status" -eq 0 ]]
    [[ "$output" == *"hello"* ]]
}

@test "shlib::ui_spinner restores cursor under set -e on failure" {
    # Plain command call in a strict-mode shell: bats `run` would suppress
    # set -e and hide this bug
    run bash -c "source '${PROJECT_DIR}/../shlib.bash'; shlib::ui_spinner 'Testing' false"
    [[ "$status" -eq 1 ]]
    [[ "$output" == *$'\033[?25h'* ]]
}

@test "shlib::ui_spinner with missing command returns 1" {
    run shlib::ui_spinner "Testing"
    [[ "$status" -eq 1 ]]
}

@test "shlib::ui_spinner with no arguments returns 1" {
    run shlib::ui_spinner
    [[ "$status" -eq 1 ]]
}

@test "shlib::ui_spinner keeps spinner frames off command stdout" {
    local out
    out=$(shlib::ui_spinner "Testing" echo hello 2>/dev/null)
    [[ "$out" == "hello" ]]
}
