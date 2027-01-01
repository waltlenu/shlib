@test "shlib::ui_progress displays 0 percent" {
    run bash -c "source ./shlib.bash && shlib::ui_progress 0 100"
    [[ "$output" == *"0%"* ]]
}

@test "shlib::ui_progress displays 50 percent" {
    run bash -c "source ./shlib.bash && shlib::ui_progress 50 100"
    [[ "$output" == *"50%"* ]]
}

@test "shlib::ui_progress displays 100 percent with newline" {
    run bash -c "source ./shlib.bash && shlib::ui_progress 100 100"
    [[ "$output" == *"100%"* ]]
}

@test "shlib::ui_progress rejects zero total" {
    run bash -c "source ./shlib.bash && shlib::ui_progress 50 0"
    [[ "$status" -eq 1 ]]
}

@test "shlib::ui_progress rejects non-numeric current" {
    run bash -c "source ./shlib.bash && shlib::ui_progress abc 100"
    [[ "$status" -eq 1 ]]
}

@test "shlib::ui_progress rejects non-numeric total" {
    run bash -c "source ./shlib.bash && shlib::ui_progress 50 xyz"
    [[ "$status" -eq 1 ]]
}

@test "shlib::ui_progress handles custom width" {
    run bash -c "source ./shlib.bash && shlib::ui_progress 50 100 20"
    [[ "$output" == *"50%"* ]]
}
