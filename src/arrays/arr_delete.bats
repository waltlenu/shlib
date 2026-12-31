@test "shlib::arr_delete removes element by index" {
    local -a arr=(a b c d)
    shlib::arr_delete arr 1
    [[ "${#arr[@]}" == "3" ]]
    [[ "${arr[0]}" == "a" ]]
    [[ "${arr[1]}" == "c" ]]
    [[ "${arr[2]}" == "d" ]]
}

@test "shlib::arr_delete removes first element" {
    local -a arr=(a b c)
    shlib::arr_delete arr 0
    [[ "${#arr[@]}" == "2" ]]
    [[ "${arr[0]}" == "b" ]]
}

@test "shlib::arr_delete removes last element" {
    local -a arr=(a b c)
    shlib::arr_delete arr 2
    [[ "${#arr[@]}" == "2" ]]
    [[ "${arr[1]}" == "b" ]]
}

@test "shlib::arr_delete rejects negative index" {
    local -a arr=(a b c)
    local status=0
    shlib::arr_delete arr -1 || status=$?
    [[ $status -eq 1 ]]
    [[ ${#arr[@]} -eq 3 ]]
    [[ "${arr[0]}" == "a" ]]
    [[ "${arr[1]}" == "b" ]]
    [[ "${arr[2]}" == "c" ]]
}

@test "shlib::arr_delete rejects out-of-bounds index" {
    local -a arr=(a b c)
    local status=0
    shlib::arr_delete arr 100 || status=$?
    [[ $status -eq 1 ]]
    [[ ${#arr[@]} -eq 3 ]]
}

@test "shlib::arr_delete rejects non-integer index" {
    local -a arr=(a b c)
    local status=0
    shlib::arr_delete arr abc || status=$?
    [[ $status -eq 1 ]]
    [[ ${#arr[@]} -eq 3 ]]
}

@test "shlib::arr_delete with leading-zero index" {
    local -a arr=(a b c d)
    shlib::arr_delete arr 01
    [[ ${#arr[@]} -eq 3 ]]
    [[ "${arr[0]}" == "a" ]]
    [[ "${arr[1]}" == "c" ]]
    [[ "${arr[2]}" == "d" ]]
}
