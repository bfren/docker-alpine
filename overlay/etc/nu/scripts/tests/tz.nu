use std/assert
use ../bf/tz.nu *


#======================================================================================================================
# current
#======================================================================================================================

export def current__returns_contents_of_timezone_file [] {
    let result = current
    let expected = open --raw /etc/timezone | str trim

    assert ($result | is-not-empty) "current returns an empty timezone"
    assert equal $expected ($result | str trim)
}


#======================================================================================================================
# main
#======================================================================================================================

# main is only called in ways that change nothing: tests run in parallel, and /etc/localtime is shared

export def main__timezone_is_already_set__does_nothing [] {
    # run in a separate process so the message can be captured - it is only written when nothing is changed
    let tz = current
    let cmd = $"use /etc/nu/scripts/bf/tz.nu; tz ($tz)"

    let result = ^$nu.current-exe --no-config-file --commands $cmd | complete

    assert str contains $result.stdout $"Timezone is already ($tz)."
}

export def main__unknown_timezone__returns_error [] {
    let tz = $"Nowhere/(random chars)"

    assert error {|| tz $tz } $"($tz) is not a recognise timezone."
}

export def main__timezone_definitions_are_installed [] {
    # tzdata is installed when the image is built, so any timezone can be set without network access
    for tz in ["Europe/Paris" "America/New_York" "Asia/Tokyo"] {
        assert ($"/usr/share/zoneinfo/($tz)" | path type | $in == "file") $"($tz) is not installed"
    }
}
