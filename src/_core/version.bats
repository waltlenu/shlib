@test "shlib::version format matches semver 2.0.0 pattern" {
    run shlib::version
    # Semver 2.0.0: major.minor.patch, optional prerelease (-x.y),
    # optional build metadata (+x.y). POSIX ERE (bash =~) has no
    # non-capturing groups, so groups below are capturing.
    [[ "$output" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z-]+(\.[0-9A-Za-z-]+)*)?(\+[0-9A-Za-z-]+(\.[0-9A-Za-z-]+)*)?$ ]]
}

@test "shlib::version outputs version string" {
    ver="$(shlib::version)"
    [[ "${ver}" == "${SHLIB_VERSION}" ]]
}
