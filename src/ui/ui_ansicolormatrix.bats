@test "shlib::ui_ansicolormatrix outputs standard color combinations" {
    run shlib::ui_ansicolormatrix
    [[ "$status" -eq 0 ]]
    [[ "$output" == *"Foreground / Background Combinations (Standard Colors)"* ]]
    [[ "$output" == *"40"* ]]
    [[ "$output" == *"30"* ]]
}

@test "shlib::ui_ansicolormatrix renders all 64 combinations" {
    run shlib::ui_ansicolormatrix
    local cells
    cells=$(grep -o 'Txt' <<<"$output" | wc -l)
    [[ "$cells" -eq 64 ]]
    [[ "$output" == *$'\033[30;40m'* ]]
    [[ "$output" == *$'\033[37;47m'* ]]
}
