@test "shlib::ui_header outputs bold message" {
    run shlib::ui_header "test header"
    [[ "${output}" == $'\033[1mtest header\033[0m' ]]
    local lines
    lines=$(shlib::ui_header "test header" | wc -l)
    [[ "$lines" -eq 1 ]]
}

@test "shlib::ui_header with empty string" {
    run shlib::ui_header ""
    [[ "$status" -eq 0 ]]
    # Output should just be the ANSI codes with empty content
    [[ "${output}" == $'\033[1m\033[0m' ]]
}
