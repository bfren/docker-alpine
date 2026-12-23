use handle.nu
use write.nu

# bfren platform prefix for namespacing environment variables
export const prefix = "BF_"

# Path to the environment variable store - uses BF_ETC so each test can have its own store, because tests run in parallel
# and envdir fails if a file is deleted while it is reading the directory (bf-withenv must use the same path)
def env_dir []: nothing -> string { $"(main ETC "/etc/bf")/env.d" }

# Returns the value of an environment variable - if $default_value is not set and the variable does not exist,
# an error will be thrown
export def main [
    key: string         # Environment variable key - the BF_ prefix will be added automatically
    default_value?: any # Optional default value to use if the variable cannot be found
    --no-prefix (-P)    # Do not add the BF_ prefix
    --safe (-s)         # If set, an empty string will be returned if the value is not found in $env
]: nothing -> any {
    # add (or don't add!) the BF_ prefix
    let prefixed = if $no_prefix { $key } else { add_prefix $key }

    # return the value if it exists
    let value = $env | get --optional $prefixed
    if ($value | is-not-empty) { return $value }

    # return the default value if it is set
    if ($default_value | is-not-empty) { return $default_value }

    # return nothing if $safe is set
    if $safe { return "" }

    # otherwise output with an error
    write error $"Unable to get environment variable ($prefixed)." env
}

# Adds the BF_ prefix to $key
def add_prefix [key: string]: nothing -> string { $prefix + $key }

# Apply permissions for the environment variables directory - everyone can read it, only root can write to it, because
# root scripts load it into their environment (a writable store would let any user set PATH for root) -
# we do this using the external chmod so the env.nu submodule can be used in ch.nu
export def apply_perms [
    dir?: string    # Directory to apply permissions to (default: the environment variable store)
]: nothing -> string {
    let use_dir = $dir | default (env_dir)
    { ^chmod -R a+rX,go-w $use_dir } | handle -i
}

# Returns true if $key exists in the environment and is equal to 1
export def check [
    key: string         # Environment variable key - the BF_ prefix will be added automatically
    --no-prefix (-P)    # Do not add the BF_ prefix
]: nothing -> bool {
    let value = "1"
    test --no-prefix=($no_prefix) $key $value
}

# Returns true if the BF_DEBUG environment variable is set to 1
export def debug []: nothing -> bool { check DEBUG }

# Returns true if $key does not exist in the environment, or is empty
export def empty [
    key: string         # Environment variable key - the BF_ prefix will be added automatically
    --no-prefix (-P)    # Do not add the BF_ prefix
]: nothing -> bool {
    test --no-prefix=($no_prefix) $key ""
}

# Load shared environment into the current $env
export def --env load [
    x_prefix?: string       # If $set_executable is added, $prefix will be added before the name of the current script
    --set-executable (-x)   # Whether or not to set BF_X to the current script
]: nothing -> nothing {
    # load environment variables from shared directory
    let loaded = { ^bf-withenv env }
        | handle env/load
        | lines
        | parse "{key}={val}"
        | transpose -i -r -d
    try { load-env $loaded }

    # set current script
    if $set_executable { x_set $x_prefix }
}

# Save an environment variable to the bfren environment
export def --env set [
    key: string         # Environment variable key name - the BF_ prefix will be added automatically
    value: any          # Environment variable value
    --no-prefix (-P)    # Do not add the BF_ prefix
]: nothing -> nothing {
    # add (or don't add!) the BF_ prefix
    let prefixed = if $no_prefix { $key } else { add_prefix $key }

    # if the value is empty, unset / hide the variable
    if ($value | is-empty) {
        unset --no-prefix $prefixed
        return
    }

    # save to current environment
    load-env {$prefixed: $value}

    # create persistence file and apply permissions
    $value | save --force $"(env_dir)/($prefixed)"
    apply_perms

    # output for debugging purposes
    write debug $"($prefixed)=($value)." env/set
}

# Show all bfren platform environment variables
export def show []: nothing -> nothing {
    $env
        | record where key starts-with $prefix
        | sort --natural
        | print
}

# Store incoming environment variables
export def store []: nothing -> string {
    # these environment variables are set by the shell or by nu for the current process only, so must not be stored
    let ignore = [
        "CURRENT_FILE"
        "FILE_PWD"
        "LAST_EXIT_CODE"
        "NU_VERSION"
        "PROCESS_PATH"
        "PWD"
        "SHLVL"
    ]

    # load incoming environment, parse and save to environment directory - env -0 separates variables with NUL, so
    # values can contain newlines (envdir loads the first line)
    let save = {|x: record<key: string, val: string>|
        if $x.key not-in $ignore {
            $x.val | save --force $"(env_dir)/($x.key)"
        }
    }
    ^env -0
        | split row (char nul)
        | parse "{key}={val}"
        | each $save
        | ignore

    # apply permissions to files
    apply_perms
}

# Returns true if $key is equal to $value
export def test [
    key: string         # Environment variable key - the BF_ prefix will be added automatically
    value: string       # The value to compare against
    --no-prefix (-P)    # Do not add the BF_ prefix
]: nothing -> bool {
    # add (or don't add!) the BF_ prefix
    let prefixed = if $no_prefix { $key } else { add_prefix $key }

    # return whether or not the key value equals $value
    (main --no-prefix --safe $prefixed | into string) == $value
}

# Unset, hide and remove an environment variable
export def --env unset [
    key: string         # Environment variable key name - the BF_ prefix will be added automatically
    --no-prefix (-P)    # Do not add the BF_ prefix
]: nothing -> nothing {
    # add (or don't add!) the BF_ prefix
    let prefixed = if $no_prefix { $key } else { add_prefix $key }

    # hide from the current environment
    hide-env --ignore-errors $prefixed

    # delete persistence file
    rm --force $"(env_dir)/($prefixed)"

    # output for debugging purposes
    write debug $"($prefixed) removed." env/unset
}

# Sets the BF_X environment variable to the name of the currently executing script
export def --env x_set [
    x_prefix?: string       # If set, will be added before the name of the current script
    --override (-o): string # If set, will be used instead of CURRENT_FILE basename
]: nothing -> nothing {
    # get name of current file
    let current_file = if ($override | is-not-empty) { $override } else { try { $env.CURRENT_FILE | path basename } }
    if ($current_file | is-empty) { write error "Unable to determine current file - please use --override." env/x_set }

    # set prefixed variable - we do it directly because it doesn't need to be persisted to the environment
    # directory - it only applies to the current operation / request
    let prefixed = add_prefix X
    load-env {$prefixed: (if ($x_prefix | is-not-empty) { $"($x_prefix)/" } | $"($in)($current_file)")}
}
