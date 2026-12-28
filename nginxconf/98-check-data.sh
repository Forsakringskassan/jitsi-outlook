#!/bin/sh
# vim:sw=4:ts=4:et

set -e

entrypoint_log() {
    if [ -z "${NGINX_ENTRYPOINT_QUIET_LOGS:-}" ]; then
        echo "$@"
    fi
}

ME=$(basename "$0")
VERSION=`if [ ! -d /usr/share/nginx/html/plugin/ ];then echo ""; else ls /usr/share/nginx/html/plugin/; fi`
folders=`find /data/* -type d -maxdepth 0 | awk -F'/' '{print $3}'`

#check if short version existed
if [ -z "${VERSION}" ]; then
    entrypoint_log "$ME: warn: Could not find plugin version!"
    exit 0
fi

for folder in ${folders}; do
    if [ ! -d "/data/${folder}" ]; then
        entrypoint_log "$ME: info: Folder not found, $folder."
        continue
    fi
    case $folder in
        manifests)
            entrypoint_log "$ME: info: Merge /data/$folder into /usr/share/nginx/html/$folder/$VERSION."
            cp -rL /data/manifests/* /usr/share/nginx/html/manifests/${VERSION}
            ;;
        assets)
            entrypoint_log "$ME: info: Merge /data/$folder into /usr/share/nginx/html/plugin/$VERSION/$folder."
            cp -rL /data/assets/* /usr/share/nginx/html/plugin/${VERSION}/assets
            ;;
        configs)
            entrypoint_log "$ME: info: Merge /data/$folder into /usr/share/nginx/html/$folder."
            cp -rL /data/configs/* /usr/share/nginx/html/configs
            ;;
        commandConfig)
            entrypoint_log "$ME: info: Merge /data/$folder/config.json into /usr/share/nginx/html/plugin/$VERSION/config.json."
            cp -L /data/commandConfig/config.json /usr/share/nginx/html/plugin/${VERSION}/config.json
            ;;
        *)
            entrypoint_log "$ME: warn: Unknown folder, /data/$folder, continues."
            ;;
    esac
    entrypoint_log "$ME: info: Merge of /data/$folder into /usr/share/nginx/html/$folder/$VERSION completed."
done

entrypoint_log "$ME: info: Merging data folder completed succesfully."

exit 0
