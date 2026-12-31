@test "shlib::ui_ansistyles outputs text styles" {
    run shlib::ui_ansistyles
    [[ "$status" -eq 0 ]]
    [[ "$output" == *"Text Styles"* ]]
    [[ "$output" == *"Bold"* ]]
    [[ "$output" == *"Underline"* ]]
    [[ "$output" == *"Italic"* ]]
}

@test "shlib::ui_ansistyles renders all 9 style rows" {
    run shlib::ui_ansistyles
    local rows
    rows=$(grep -c 'Sample Text' <<<"$output")
    [[ "$rows" -eq 9 ]]
}

@test "shlib::ui_ansistyles includes every style code" {
    run shlib::ui_ansistyles
    local code
    for code in 0 1 2 3 4 5 7 8 9; do
        if [[ "$output" != *$'\033['"$code"m* ]]; then
            printf 'missing style code %s\n' "$code" >&2
            return 1
        fi
    done
}
