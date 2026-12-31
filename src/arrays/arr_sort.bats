@test "shlib::arr_sort handles numbers as strings" {
    local -a arr=(10 2 1 20)
    shlib::arr_sort arr
    [[ "${arr[0]}" == "1" ]]
    [[ "${arr[1]}" == "10" ]]
    [[ "${arr[2]}" == "2" ]]
    [[ "${arr[3]}" == "20" ]]
}

@test "shlib::arr_sort handles single element" {
    local -a arr=(only)
    shlib::arr_sort arr
    [[ "${arr[0]}" == "only" ]]
}

@test "shlib::arr_sort sorts alphabetically" {
    local -a arr=(cherry apple banana)
    shlib::arr_sort arr
    [[ "${arr[0]}" == "apple" ]]
    [[ "${arr[1]}" == "banana" ]]
    [[ "${arr[2]}" == "cherry" ]]
}

@test "shlib::arr_sort with empty array" {
    local -a arr=()
    shlib::arr_sort arr
    [[ ${#arr[@]} -eq 0 ]]
}

@test "shlib::arr_sort preserves empty elements" {
    local -a arr=("b" "" "a")
    shlib::arr_sort arr
    [[ ${#arr[@]} -eq 3 ]]
    [[ "${arr[0]}" == "" ]]
    [[ "${arr[1]}" == "a" ]]
    [[ "${arr[2]}" == "b" ]]
}

@test "shlib::arr_sort does not glob-expand elements" {
    local -a arr=("a*b" "x")
    local tmpdir
    tmpdir=$(mktemp -d)
    touch "$tmpdir/axb"
    pushd "$tmpdir" >/dev/null
    shlib::arr_sort arr
    popd >/dev/null
    [[ ${#arr[@]} -eq 2 ]]
    [[ " ${arr[*]} " == *"a*b"* ]]
    rm -rf "$tmpdir"
}

@test "shlib::arr_sort preserves elements containing newlines" {
    local -a arr=("b" $'a\nb' "a")
    shlib::arr_sort arr
    [[ ${#arr[@]} -eq 3 ]]
    [[ "${arr[0]}" == "a" ]]
    [[ "${arr[1]}" == $'a\nb' ]]
    [[ "${arr[2]}" == "b" ]]
}

@test "shlib::arr_sort uses byte-wise lexicographic order" {
    local -a arr=(a B c A)
    shlib::arr_sort arr
    [[ "${arr[0]}" == "A" ]]
    [[ "${arr[1]}" == "B" ]]
    [[ "${arr[2]}" == "a" ]]
    [[ "${arr[3]}" == "c" ]]
}
