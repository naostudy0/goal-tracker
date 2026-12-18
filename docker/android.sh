#!/bin/sh
set -eu

mode=app
case "${1:-}" in
    '') ;;
    --smoke) mode=smoke ;;
    *) echo "Usage: sh docker/android.sh [--smoke]" >&2; exit 2 ;;
esac

repo=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
if [ "$mode" = app ] && [ ! -f "$repo/pubspec.yaml" ]; then
    echo "pubspec.yaml is missing. Run with --smoke to verify the Docker toolchain." >&2
    exit 1
fi

inputs=$(mktemp -d)
container=
cleanup() {
    original_exit=$?
    if ! rm -rf "$inputs"; then
        printf 'Could not remove temporary build inputs: %s\n' "$inputs" >&2
        [ "$original_exit" -ne 0 ] || original_exit=1
    fi
    if [ -n "$container" ] && ! docker rm -f "$container" >/dev/null; then
        printf 'Could not remove build container: %s\n' "$container" >&2
        [ "$original_exit" -ne 0 ] || original_exit=1
    fi
    exit "$original_exit"
}
trap cleanup EXIT

if [ "$mode" = app ]; then
    git -C "$repo" ls-files -z --cached --others --exclude-standard -- \
        .metadata analysis_options.yaml android assets build.yaml lib \
        l10n.yaml pubspec.lock pubspec.yaml test \
        ':(exclude,glob)android/**/local.properties' \
        ':(exclude,glob)android/**/key.properties' \
        ':(exclude,glob)android/**/*.keystore' \
        ':(exclude,glob)android/**/*.jks' > "$inputs/candidates"
    # Archive regular files from the current working tree with NUL-safe paths.
    (
        cd "$repo"
        xargs -0 sh -c '
            for path do
                if [ -f "$path" ] && [ ! -L "$path" ]; then
                    printf "%s\000" "$path"
                fi
            done
        ' sh < "$inputs/candidates" > "$inputs/paths"
    )
    # Keep macOS metadata out of the archive used on Linux.
    COPYFILE_DISABLE=1 tar -C "$repo" -cf "$inputs/source.tar" --null -T "$inputs/paths"
    chmod 644 "$inputs/source.tar"
fi

image_id=$(docker image inspect --format '{{.Id}}' "${GOAL_TRACKER_ANDROID_IMAGE:-goal-tracker-android:local}")
printf 'Build image: %s\n' "$image_id"
container=$(docker create --pull=never --platform linux/amd64 "$image_id" \
    sh -eu -c '
        mkdir /tmp/goal-tracker
        cd /tmp/goal-tracker
        if [ "$1" = smoke ]; then
            flutter create --platforms=android --project-name goal_tracker_smoke --no-pub .
        else
            tar -xf /tmp/goal-tracker-source.tar
        fi
        flutter pub get
        flutter analyze --no-pub
        flutter test --no-pub
        flutter build apk --debug --no-pub
    ' sh "$mode")
if [ "$mode" = app ]; then
    docker cp "$inputs/source.tar" "$container:/tmp/goal-tracker-source.tar"
fi
docker start -a "$container"
build_exit=$(docker wait "$container")
[ "$build_exit" -eq 0 ] || exit "$build_exit"

output=$(mktemp -d "${TMPDIR:-/tmp}/goal-tracker-apk.XXXXXX")
docker cp "$container:/tmp/goal-tracker/build/app/outputs/flutter-apk/app-debug.apk" "$output/app-debug.apk"
printf 'Debug APK: %s\n' "$output/app-debug.apk"
