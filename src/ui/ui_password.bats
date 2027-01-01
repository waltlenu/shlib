@test "shlib::ui_password stores password in variable" {
    local pwd
    shlib::ui_password pwd "Enter: " <<<"secret123" 2>/dev/null
    [[ "$pwd" == "secret123" ]]
}

@test "shlib::ui_password handles empty password" {
    local pwd
    shlib::ui_password pwd <<<"" 2>/dev/null
    [[ -z "$pwd" ]]
}

@test "shlib::ui_password uses default prompt" {
    local pwd
    shlib::ui_password pwd <<<"test" 2>/dev/null
    [[ "$pwd" == "test" ]]
}

@test "shlib::ui_password handles special characters" {
    local pwd
    shlib::ui_password pwd <<<'p@ssw0rd!#' 2>/dev/null
    [[ "$pwd" == 'p@ssw0rd!#' ]]
}
