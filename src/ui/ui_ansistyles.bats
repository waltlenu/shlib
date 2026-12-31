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

@test "shlib::ui_ansistyles pairs each style name with its code" {
    run shlib::ui_ansistyles
    local i name code line found
    for i in "${!SHLIB_ANSI_STYLENAMES[@]}"; do
        name="${SHLIB_ANSI_STYLENAMES[$i]}"
        code="${SHLIB_ANSI_STYLECODES[$i]}"
        found=0
        while IFS= read -r line; do
            if [[ "$line" == *"$name"* ]]; then
                [[ "$line" == *$'\033['"$code"m* ]] || return 1
                found=1
            fi
        done <<<"$output"
        [[ $found -eq 1 ]]
    done
}

@test "shlib::ui_ansistyles code column has no literal escape text" {
    run shlib::ui_ansistyles
    [[ "$output" != *'\033['* ]]
}
