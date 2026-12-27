#!/bin/sh
#
# Gives the example a name of its own: tools/rename.sh CatFacts
set -eu
cd "$(dirname "$0")/.."

name=${1:-}
case "$name" in
    '' | [!A-Za-z]* | *[!A-Za-z0-9]*)
        echo "Usage: tools/rename.sh NAME, with only letters and digits in it, and a letter first" >&2
        exit 1
        ;;
esac
if [ ! -d MyPlugin ] || [ -e "$name" ]; then
    echo "There is no MyPlugin to rename, or $name is there already." >&2
    exit 1
fi

for file in MyPlugin/MyPlugin.cs MyPlugin/package.json; do
    sed "s/MyPlugin/$name/g" "$file" >"$file.new"
    mv "$file.new" "$file"
done
mv MyPlugin/MyPlugin.cs "MyPlugin/$name.cs"
mv MyPlugin/MyPlugin.csproj "MyPlugin/$name.csproj"
mv MyPlugin "$name"
echo "It is $name now. Change what $name/package.json says about it, and the README."
