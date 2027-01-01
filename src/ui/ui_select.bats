@test "shlib::ui_select stores valid selection" {
    local result
    shlib::ui_select result "Apple" "Banana" "Cherry" <<<"2" 2>/dev/null
    [[ "$result" -eq 1 ]]
}

@test "shlib::ui_select stores first option as 0" {
    local result
    shlib::ui_select result "Apple" "Banana" "Cherry" <<<"1" 2>/dev/null
    [[ "$result" -eq 0 ]]
}

@test "shlib::ui_select stores last option correctly" {
    local result
    shlib::ui_select result "Apple" "Banana" "Cherry" <<<"3" 2>/dev/null
    [[ "$result" -eq 2 ]]
}

@test "shlib::ui_select rejects invalid number" {
    bats_require_minimum_version "1.5.0"
    local result
    run ! shlib::ui_select result "Apple" "Banana" <<<"99" 2>/dev/null
}

@test "shlib::ui_select rejects zero" {
    bats_require_minimum_version "1.5.0"
    local result
    run ! shlib::ui_select result "Apple" "Banana" <<<"0" 2>/dev/null
}

@test "shlib::ui_select rejects non-numeric input" {
    bats_require_minimum_version "1.5.0"
    local result
    run ! shlib::ui_select result "Apple" "Banana" <<<"abc" 2>/dev/null
}

@test "shlib::ui_select rejects empty options" {
    bats_require_minimum_version "1.5.0"
    local result
    run ! shlib::ui_select result 2>/dev/null
}
