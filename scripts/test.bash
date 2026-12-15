#!/bin/bash

# Enable error handling
set -e

root=$(pwd)
mkdir -p "$root/reports"

# Find directories with a pubspec.yaml and a test/ folder
find_test_dirs() {
  find . -type f -name "pubspec.yaml" -not -path "*/build/*" -exec dirname {} \; | while read -r dir; do
    if [ -d "$dir/test" ]; then
      echo "$dir"
    fi
  done
}

test_dirs=$(find_test_dirs)
if [ -z "$test_dirs" ]; then
  echo "No directories with pubspec.yaml and test/ folder found."
  exit 0
fi

# Run each package from its own directory: native assets (sqlite3 for in-memory
# Drift tests) are built only when flutter test runs inside the package.
failed=0
for dir in $test_dirs; do
  name=$(basename "$dir")
  printf "\nTesting %s\n" "$dir"
  if ! (cd "$dir" && flutter test --no-pub --coverage --file-reporter "json:$root/reports/tests_$name.json"); then
    failed=1
  fi
done

exit $failed
