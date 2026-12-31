@test "shlib::ui_hrn omits newline" {
    line_count=$(shlib::ui_hrn "" 5 "-" | wc -l)
    [[ "$line_count" -eq 0 ]]
}

@test "shlib::ui_hrn draws default width rule" {
    run shlib::ui_hrn
    [[ "${#output}" -eq 40 ]]
}

@test "shlib::ui_hrn centers label within width" {
    run shlib::ui_hrn "Title" 20
    [[ "$output" == *" Title "* ]]
    [[ "${#output}" -eq 20 ]]
}

@test "shlib::ui_hrn with custom width and character" {
    run shlib::ui_hrn "" 10 "="
    [[ "$output" == "==========" ]]
}
