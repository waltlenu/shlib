@test "shlib::ui_ansicolormatrix_bright outputs bright color combinations" {
    run shlib::ui_ansicolormatrix_bright
    [[ "$status" -eq 0 ]]
    [[ "$output" == *"Foreground / Background Combinations (Bright Colors)"* ]]
    [[ "$output" == *"100"* ]]
    [[ "$output" == *"90"* ]]
}

@test "shlib::ui_ansicolormatrix_bright renders all 64 combinations" {
    run shlib::ui_ansicolormatrix_bright
    local cells
    cells=$(grep -o 'Txt' <<<"$output" | wc -l)
    [[ "$cells" -eq 64 ]]
    [[ "$output" == *$'\033[90;100m'* ]]
    [[ "$output" == *$'\033[97;107m'* ]]
}
