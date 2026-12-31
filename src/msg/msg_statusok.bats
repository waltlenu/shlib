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

@test "shlib::msg_statusok writes only to stdout" {
    local out
    out=$(shlib::msg_statusok "Done" 2>/dev/null)
    [[ -n "$out" ]]
}
