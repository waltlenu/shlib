@test "shlib::ui_ansifgcolors outputs foreground colors" {
    run shlib::ui_ansifgcolors
    [[ "$status" -eq 0 ]]
    [[ "$output" == *"Foreground Colors"* ]]
    [[ "$output" == *"Red"* ]]
    [[ "$output" == *"Blue"* ]]
    [[ "$output" == *"Bright White"* ]]
}

@test "shlib::ui_ansifgcolors renders all 16 color rows" {
    run shlib::ui_ansifgcolors
    local rows
    rows=$(grep -c 'Sample Text' <<<"$output")
    [[ "$rows" -eq 16 ]]
}

@test "shlib::ui_ansifgcolors includes every foreground code" {
    run shlib::ui_ansifgcolors
    local code
    for code in 30 31 32 33 34 35 36 37 90 91 92 93 94 95 96 97; do
        if [[ "$output" != *$'\033['"$code"m* ]]; then
            printf 'missing foreground code %s\n' "$code" >&2
            return 1
        fi
    done
}

@test "shlib::ui_ansifgcolors code column has no literal escape text" {
    run shlib::ui_ansifgcolors
    [[ "$output" != *'\033['* ]]
}
