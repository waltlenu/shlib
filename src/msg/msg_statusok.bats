@test "shlib::msg_statusok shows green checkmark" {
    run shlib::msg_statusok "Done"
    [[ "$status" -eq 0 ]]
    [[ "$output" == *"✔"* ]]
    [[ "$output" == *"Done"* ]]
    local lines
    lines=$(shlib::msg_statusok "Done" 2>&1 | wc -l)
    [[ "$lines" -eq 1 ]]
}

@test "shlib::msg_statusok with empty message" {
    run shlib::msg_statusok ""
    [[ "$status" -eq 0 ]]
    [[ "$output" == *"✔"* ]]
}

@test "shlib::msg_statusokn omits newline" {
    line_count=$(shlib::msg_statusokn "Done" | wc -l)
    [[ "$line_count" -eq 0 ]]
}
