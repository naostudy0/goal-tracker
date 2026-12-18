FROM eclipse-temurin:21-jdk-jammy@sha256:22f88be5b263ffcbe2e2d70eeea13478a6010736146194f0bfb7f68d91d5bbf1

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates curl git libglu1-mesa libgtk-3-0 libnss3 unzip xz-utils zip \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --create-home --user-group builder \
    && install -d -o builder -g builder /opt/android-sdk /opt/flutter

ENV ANDROID_HOME=/opt/android-sdk \
    CI=true \
    DART_SUPPRESS_ANALYTICS=true \
    FLUTTER_SUPPRESS_ANALYTICS=true
ENV PATH="/opt/flutter/bin:/opt/android-sdk/cmdline-tools/latest/bin:/opt/android-sdk/platform-tools:${PATH}"

USER builder
WORKDIR /home/builder

# Flutter 3.50.3 stable.
RUN git clone --depth 1 --branch 3.50.3 https://github.com/flutter/flutter.git /opt/flutter \
    && test "$(git -C /opt/flutter rev-parse HEAD)" = 493b58a7f990b9f69491a0116208c713946ece77 \
    && flutter precache --android --linux

# Android SDK Command-line Tools 24.0.
RUN curl --fail --silent --show-error --location --retry 3 \
        https://dl.google.com/android/repository/commandlinetools-linux-17093898_latest.zip \
        --output /tmp/android-tools.zip \
    && echo 'c71a5ad028f8cd0ed744b0876beb0007f93d082a7ba3e215685bb2b6420da9d3  /tmp/android-tools.zip' | sha256sum --check \
    && unzip -q /tmp/android-tools.zip -d /tmp/android-tools \
    && mkdir -p "${ANDROID_HOME}/cmdline-tools" \
    && mv /tmp/android-tools/cmdline-tools "${ANDROID_HOME}/cmdline-tools/latest" \
    && rm -rf /tmp/android-tools.zip /tmp/android-tools

ARG ACCEPT_ANDROID_SDK_LICENSES=0
RUN test "${ACCEPT_ANDROID_SDK_LICENSES}" = 1 \
    && yes | sdkmanager --licenses >/dev/null \
    && sdkmanager "platform-tools" "platforms;android-36" "build-tools;36.0.0" "ndk;28.2.13676358"

# File watching is unnecessary for one-shot builds and can fail under emulation.
RUN mkdir -p /home/builder/.gradle \
    && printf '%s\n' 'org.gradle.vfs.watch=false' > /home/builder/.gradle/gradle.properties
