@test "shlib::time_today matches current date" {
    local before after
    before=$(date +%Y-%m-%d)
    run shlib::time_today
    after=$(date +%Y-%m-%d)
    # Bracket the clock read so a midnight rollover cannot flake the test
    [[ "$output" == "$before" || "$output" == "$after" ]]
}

@test "shlib::time_today returns YYYY-MM-DD format" {
    run shlib::time_today
    [[ "$status" -eq 0 ]]
    [[ "$output" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]]
}
