@test "shlib::ui_confirm returns 0 for 'y'" {
    shlib::ui_confirm "Continue?" <<<"y"
}

@test "shlib::ui_confirm returns 0 for 'Y'" {
    shlib::ui_confirm "Continue?" <<<"Y"
}

@test "shlib::ui_confirm returns 0 for 'yes'" {
    shlib::ui_confirm "Continue?" <<<"yes"
}

@test "shlib::ui_confirm returns 1 for 'n'" {
    bats_require_minimum_version "1.5.0"
    run ! shlib::ui_confirm "Continue?" <<<"n"
}

@test "shlib::ui_confirm returns 1 for 'no'" {
    bats_require_minimum_version "1.5.0"
    run ! shlib::ui_confirm "Continue?" <<<"no"
}

@test "shlib::ui_confirm uses default 'n' on empty input" {
    bats_require_minimum_version "1.5.0"
    run ! shlib::ui_confirm "Continue?" <<<""
}

@test "shlib::ui_confirm uses default 'y' when specified" {
    shlib::ui_confirm "Continue?" "y" <<<""
}
