@test "shlib::ui_banner always succeeds with builtin fallback" {
    run shlib::ui_banner "TEST"
    [[ "$status" -eq 0 ]]
    [[ -n "$output" ]]
}

@test "shlib::ui_banner_builtin converts lowercase to uppercase" {
    run shlib::ui_banner_builtin "hello"
    [[ "$status" -eq 0 ]]
    [[ "$output" == *"█"* ]]
}

@test "shlib::ui_banner_builtin handles empty string" {
    run shlib::ui_banner_builtin ""
    [[ "$status" -eq 0 ]]
}

@test "shlib::ui_banner_builtin renders 5 lines" {
    run shlib::ui_banner_builtin "A B"
    [[ "$status" -eq 0 ]]
    local lines
    lines=$(echo "$output" | wc -l | tr -d ' ')
    [[ "$lines" -eq 5 ]]
}

@test "shlib::ui_banner_builtin renders alphanumeric characters" {
    run shlib::ui_banner_builtin "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
    [[ "$status" -eq 0 ]]
    [[ "$output" == *"█"* ]]
}

@test "shlib::ui_banner_builtin renders supported punctuation" {
    run shlib::ui_banner_builtin "!?.-:_"
    [[ "$status" -eq 0 ]]
    local lines
    lines=$(echo "$output" | wc -l | tr -d ' ')
    [[ "$lines" -eq 5 ]]
}

@test "shlib::ui_banner_figlet fails without figlet" {
    # Skip if figlet is installed
    if command -v figlet >/dev/null 2>&1; then
        skip "figlet is installed"
    fi
    run shlib::ui_banner_figlet "TEST"
    [[ "$status" -eq 1 ]]
}

@test "shlib::ui_banner_figlet works when figlet installed" {
    # Skip if figlet is not installed
    if ! command -v figlet >/dev/null 2>&1; then
        skip "figlet is not installed"
    fi
    run shlib::ui_banner_figlet "TEST"
    [[ "$status" -eq 0 ]]
    [[ -n "$output" ]]
}

@test "shlib::ui_banner_toilet fails without toilet" {
    # Skip if toilet is installed
    if command -v toilet >/dev/null 2>&1; then
        skip "toilet is installed"
    fi
    run shlib::ui_banner_toilet "TEST"
    [[ "$status" -eq 1 ]]
}

@test "shlib::ui_banner_toilet works when toilet installed" {
    # Skip if toilet is not installed
    if ! command -v toilet >/dev/null 2>&1; then
        skip "toilet is not installed"
    fi
    run shlib::ui_banner_toilet "TEST"
    [[ "$status" -eq 0 ]]
    [[ -n "$output" ]]
}
