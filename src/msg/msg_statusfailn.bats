@test "shlib::msg_statusfailn omits newline" {
    line_count=$(shlib::msg_statusfailn "Error" | wc -l)
    [[ "$line_count" -eq 0 ]]
}

@test "shlib::msg_statusfailn shows red X and message" {
    run shlib::msg_statusfailn "Error"
    [[ "$status" -eq 0 ]]
    [[ "$output" == *$'\033[31m✖\033[0m  Error' ]]
}
