@test "shlib::msg_statusokn omits newline" {
    line_count=$(shlib::msg_statusokn "Done" | wc -l)
    [[ "$line_count" -eq 0 ]]
}

@test "shlib::msg_statusokn shows green checkmark and message" {
    run shlib::msg_statusokn "Done"
    [[ "$status" -eq 0 ]]
    [[ "$output" == *$'\033[32m✔\033[0m  Done' ]]
}
