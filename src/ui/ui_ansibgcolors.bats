@test "shlib::ui_ansibgcolors outputs background colors" {
    run shlib::ui_ansibgcolors
    [[ "$status" -eq 0 ]]
    [[ "$output" == *"Background Colors"* ]]
    [[ "$output" == *"Red"* ]]
    [[ "$output" == *"Blue"* ]]
}

@test "shlib::ui_ansibgcolors renders all 16 color rows" {
    run shlib::ui_ansibgcolors
    local rows
    rows=$(grep -c 'Sample Text' <<<"$output")
    [[ "$rows" -eq 16 ]]
}

@test "shlib::ui_ansibgcolors includes every background code" {
    run shlib::ui_ansibgcolors
    local code
    for code in 40 41 42 43 44 45 46 47 100 101 102 103 104 105 106 107; do
        if [[ "$output" != *$'\033['"$code"';'* ]]; then
            printf 'missing background code %s\n' "$code" >&2
            return 1
        fi
    done
}

@test "shlib::ui_ansibgcolors uses contrasting foreground" {
    run shlib::ui_ansibgcolors
    # Dark backgrounds get bright white foreground, light ones get black
    [[ "$output" == *$'\033[40;97m'* ]]
    [[ "$output" == *$'\033[47;30m'* ]]
}

@test "shlib::ui_ansibgcolors code column has no literal escape text" {
    run shlib::ui_ansibgcolors
    [[ "$output" != *'\033['* ]]
}

@test "shlib::ui_ansibgcolors uses dark text on yellow and light text on blue" {
    run shlib::ui_ansibgcolors
    [[ "$output" == *$'\033[43;30m'* ]]
    [[ "$output" == *$'\033[44;97m'* ]]
    [[ "$output" == *$'\033[103;30m'* ]]
    [[ "$output" == *$'\033[104;97m'* ]]
}
