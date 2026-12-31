#!/bin/bash

# modern browser UA; some servers (e.g. odroid.in) return 404 to wget's default UA
USER_AGENT="Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36"

function resolve_final_url ( )
{
    wget -S -nv --spider -N --content-disposition --user-agent="${USER_AGENT}" "$@" 2>&1 | grep -e Location | tail -n 1 | sed -e 's/^.*Location:\s*//'
}

function get_arch_linux_mirror ( )
{
    local parent="$*"
    local mirror=
    for i in $(seq 1 30); do
        mirror=$(resolve_final_url "${parent}")
    if [[ -z ${mirror} ]]; then
        mirror="${parent}"
        break
    # skip greek mirror, does not return the modify time and file will download everytime
    elif [[ "${mirror}" =~ /gr.mirror.archlinuxarm.org ]]; then
        mirror="${parent}"
        continue
    else
        break
    fi
    done
    echo "${mirror}"
}


function download_if_newer ( )
{
    echo "Downloading" "$@"
    # use -P to specify the output directory
    wget --backups=5 -N --content-disposition --user-agent="${USER_AGENT}" "$@"
}

function download_if_newer_arch_linux ( )
{
    echo "Resolving" "$@"
    download_if_newer "$(get_arch_linux_mirror "$@")"
}

function get_file_name_from_url ( )
{
    local file_name="$*"
    #get file name part
    file_name="${file_name##*/}"
    #remove query string
    file_name="${file_name%%\?*}"
    #unescape url encoded names
    file_name=$(printf '%b' "${file_name//%/\\x}")
    echo "${file_name}"
}
