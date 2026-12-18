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
    if [ -n "$container" ]; then
        docker rm -f "$container" >/dev/null
    fi
    rm -rf "$inputs"
}
trap cleanup EXIT

if [ "$mode" = app ]; then
    # Copy only project inputs. Keep machine-local Android settings and workspace
    # files out of the container even when the source tree has uncommitted changes.
    git -C "$repo" ls-files -z --cached --others --exclude-standard -- \
        .metadata analysis_options.yaml android assets build.yaml lib \
        l10n.yaml pubspec.lock pubspec.yaml test > "$inputs/paths"
    tar -C "$repo" -cf "$inputs/source.tar" --null -T "$inputs/paths"
    chmod 644 "$inputs/source.tar"
fi

container=$(docker create --platform linux/amd64 goal-tracker-android:local \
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
