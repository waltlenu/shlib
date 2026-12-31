@test "shlib::ui_headern outputs bold message" {
    run shlib::ui_headern "test header"
    [[ "${output}" == $'\033[1mtest header\033[0m' ]]
    local lines
    lines=$(shlib::ui_headern "test header" | wc -l)
    [[ "$lines" -eq 0 ]]
}

@test "shlib::ui_headern with empty string" {
    run shlib::ui_headern ""
    [[ "$status" -eq 0 ]]
    [[ "${output}" == $'\033[1m\033[0m' ]]
    local lines
    lines=$(shlib::ui_headern "" | wc -l)
    [[ "$lines" -eq 0 ]]
}
