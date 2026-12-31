@test "shlib::time_now and time_nowiso return consistent timestamps" {
    export TZ=UTC
    local t1 t2 iso e1 e2
    t1=$(shlib::time_now)
    iso=$(shlib::time_nowiso)
    t2=$(shlib::time_now)
    # Bracket the ISO read: it must match one of the surrounding seconds
    e1=$(shlib::time_fromunix "$t1" "%Y-%m-%dT%H:%M:%S")
    e2=$(shlib::time_fromunix "$t2" "%Y-%m-%dT%H:%M:%S")
    [[ "${iso%Z}" == "$e1" || "${iso%Z}" == "$e2" ]]
}

@test "shlib::time_nowiso ignores invalid argument and returns UTC" {
    run shlib::time_nowiso invalid
    [[ "$status" -eq 0 ]]
    [[ "$output" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$ ]]
}

@test "shlib::time_nowiso local returns local ISO format" {
    run shlib::time_nowiso local
    [[ "$status" -eq 0 ]]
    [[ "$output" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}[+-][0-9]{2}:[0-9]{2}$ ]]
}

@test "shlib::time_nowiso returns UTC ISO format" {
    run shlib::time_nowiso
    [[ "$status" -eq 0 ]]
    [[ "$output" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$ ]]
}
