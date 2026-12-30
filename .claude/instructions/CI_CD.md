# CI/CD with fastlane

Every pipeline step is a fastlane lane, so CI and local machines run the same commands.
Save this file as `instructions/CI_CD.md`.

## Rules

- Always run `bundle exec fastlane <lane>`, never the global `fastlane`.
- Commit `Gemfile`, `Gemfile.lock` and `fastlane/`. Never commit keys, `.p8` files, certificates or `.env` files.
- CI never records snapshots or creates certificates.
- Do not run `beta` or `release` unless the user asks for it.
- Do not disable a failing check to make the pipeline pass.

## Setup

Requires Ruby 3.0+ and Xcode 26+.

`Gemfile`:

```ruby
source "https://rubygems.org"

gem "fastlane", "~> 2.243"
```

```bash
bundle install
bundle exec fastlane lanes   # Lists the available lanes
```

`fastlane/Appfile`:

```ruby
app_identifier(ENV.fetch("APP_IDENTIFIER", "com.example.MarkdownLab"))
team_id(ENV["TEAM_ID"])
```

`fastlane/Matchfile`:

```ruby
git_url(ENV["MATCH_GIT_URL"])
storage_mode("git")
type("appstore")
```

Xcode project requirements:

- The `MarkdownLab` scheme is **shared** and includes the unit and UI test targets.
- Release uses manual signing with the profile `match AppStore <bundle id>`.
- `CFBundleVersion` is `$(CURRENT_PROJECT_VERSION)`.

## Lanes

| Lane | What it does |
|---|---|
| `lint` | Checks formatting with `swift format`, without changing files |
| `test` | Runs unit, snapshot and UI tests. Snapshots are compare-only |
| `record_snapshots` | Records new reference images. Local use only |
| `ci` | `lint` + `test` |
| `beta` | Signs, archives and uploads to TestFlight |
| `release` | Signs, archives and uploads to App Store Connect, without submitting for review |

`fastlane/Fastfile`:

```ruby
default_platform(:ios)

SCHEME = "MarkdownLab"
# Snapshots depend on the device and OS. Keep both pinned.
TEST_DEVICE = ENV.fetch("TEST_DEVICE", "iPhone 17 (26.3)")

platform :ios do
  before_all do
    setup_ci if ENV["CI"]
  end

  desc "Check formatting"
  lane :lint do
    # sh runs inside fastlane/, hence the ../
    sh("swift", "format", "lint", "--strict", "--recursive", "--parallel",
       "../MarkdownLab", "../MarkdownLabTests", "../MarkdownLabUITests")
  end

  desc "Run unit, snapshot and UI tests"
  lane :test do
    # xcodebuild strips TEST_RUNNER_ and passes the rest to the test process
    ENV["TEST_RUNNER_SNAPSHOT_TESTING_RECORD"] = "never"
    run_tests(
      scheme: SCHEME,
      device: TEST_DEVICE,
      code_coverage: true,
      result_bundle: true,
      output_directory: "build/tests"
    )
  end

  desc "Record snapshot references (local only)"
  lane :record_snapshots do
    UI.user_error!("Snapshots cannot be recorded on CI") if ENV["CI"]
    ENV["TEST_RUNNER_SNAPSHOT_TESTING_RECORD"] = "all"
    run_tests(
      scheme: SCHEME,
      device: TEST_DEVICE,
      only_testing: ["MarkdownLabTests"],
      fail_build: false # Recording always reports a failure
    )
    UI.important("Review every changed image, then run the test lane")
  end

  desc "Everything a pull request must pass"
  lane :ci do
    lint
    test
  end

  desc "Upload a build to TestFlight"
  lane :beta do
    archive
    upload_to_testflight(skip_waiting_for_build_processing: true)
  end

  desc "Upload a build to App Store Connect"
  lane :release do
    archive
    upload_to_app_store(
      submit_for_review: false,
      skip_metadata: true,
      skip_screenshots: true,
      precheck_include_in_app_purchases: false,
      force: true
    )
  end

  private_lane :archive do
    app_store_connect_api_key(
      key_id: ENV.fetch("ASC_KEY_ID"),
      issuer_id: ENV.fetch("ASC_ISSUER_ID"),
      key_content: ENV.fetch("ASC_KEY_CONTENT"),
      is_key_content_base64: true
    )
    match(type: "appstore", readonly: true)

    build_number = latest_testflight_build_number(initial_build_number: 0) + 1
    build_app(
      scheme: SCHEME,
      clean: true,
      export_method: "app-store",
      output_directory: "build",
      xcargs: "CURRENT_PROJECT_VERSION=#{build_number}"
    )
  end
end
```

## Secrets

Store them as CI secrets, never in the repository.

| Variable | Contents |
|---|---|
| `APP_IDENTIFIER`, `TEAM_ID` | Bundle ID and Apple team |
| `ASC_KEY_ID`, `ASC_ISSUER_ID` | App Store Connect API key identifiers |
| `ASC_KEY_CONTENT` | The `.p8` file, base64-encoded |
| `MATCH_GIT_URL` | HTTPS URL of the private certificates repository |
| `MATCH_PASSWORD` | Encryption password for match |
| `MATCH_GIT_BASIC_AUTHORIZATION` | base64 of `user:token` for that repository |

Create the certificates once, from a Mac: `bundle exec fastlane match appstore`.

## GitHub Actions

`.github/workflows/ios.yml`. Pull requests and `main` run `ci`. `beta` is started by hand.

```yaml
name: iOS

on:
  pull_request:
  push:
    branches: [main]
  workflow_dispatch:

permissions:
  contents: read

concurrency:
  group: ios-${{ github.ref }}-${{ github.event_name }}
  cancel-in-progress: ${{ github.event_name == 'pull_request' }}

env:
  DEVELOPER_DIR: /Applications/Xcode_26.3.app/Contents/Developer

jobs:
  ci:
    runs-on: macos-26
    timeout-minutes: 45
    steps:
      - uses: actions/checkout@v7
      - uses: ruby/setup-ruby@v1
        with:
          ruby-version: "3.3"
          bundler-cache: true
      - run: bundle exec fastlane ci
      - uses: actions/upload-artifact@v7
        if: failure()
        with:
          name: test-results
          path: build/tests

  beta:
    if: github.event_name == 'workflow_dispatch'
    needs: ci
    runs-on: macos-26
    timeout-minutes: 45
    steps:
      - uses: actions/checkout@v7
      - uses: ruby/setup-ruby@v1
        with:
          ruby-version: "3.3"
          bundler-cache: true
      - run: bundle exec fastlane beta
        env:
          APP_IDENTIFIER: ${{ secrets.APP_IDENTIFIER }}
          TEAM_ID: ${{ secrets.TEAM_ID }}
          ASC_KEY_ID: ${{ secrets.ASC_KEY_ID }}
          ASC_ISSUER_ID: ${{ secrets.ASC_ISSUER_ID }}
          ASC_KEY_CONTENT: ${{ secrets.ASC_KEY_CONTENT }}
          MATCH_GIT_URL: ${{ secrets.MATCH_GIT_URL }}
          MATCH_PASSWORD: ${{ secrets.MATCH_PASSWORD }}
          MATCH_GIT_BASIC_AUTHORIZATION: ${{ secrets.MATCH_GIT_BASIC_AUTHORIZATION }}
```

## When CI fails

- **Snapshots:** download the `test-results` artifact and compare. Re-record only if the visual change is intended.
- **Simulator not found:** the runner image changed. Update `TEST_DEVICE` and re-record the snapshots with it.
- **Signing:** check that the match profile exists and has not expired. Do not switch to automatic signing.
