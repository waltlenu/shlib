@test "shlib::msg_statuspendingn omits newline" {
    line_count=$(shlib::msg_statuspendingn "Waiting" | wc -l)
    [[ "$line_count" -eq 0 ]]
}

@test "shlib::msg_statuspendingn shows hourglass and message" {
    run shlib::msg_statuspendingn "Waiting"
    [[ "$status" -eq 0 ]]
    [[ "$output" == *$'\033[33m⏳\033[0m  Waiting' ]]
}
