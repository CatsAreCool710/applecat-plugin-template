#!/bin/sh
#
# Makes a package of every plugin here, in artifacts/packages. It needs git and the .NET 11 SDK, and
# gets the version of AppleCat's core that tools/core.txt names.
set -eu
cd "$(dirname "$0")/.."

for project in artifacts/*.csproj; do
    if [ -e "$project" ]; then
        echo "$project is in the folder for packages. Give the plugin's folder another name." >&2
        exit 1
    fi
done

core=$(cat tools/core.txt)

# The same core every time, so that a version of yours always gives the same package.
if [ ! -d applecat.core ]; then
    git init --quiet applecat.core
fi
# Its library is found from where the core comes from.
git -C applecat.core remote get-url origin >/dev/null 2>&1 || git -C applecat.core remote add origin https://github.com/CatsAreCool710/applecat.core
if [ "$(git -C applecat.core rev-parse HEAD 2>/dev/null)" != "$core" ]; then
    if [ -n "$(git -C applecat.core status --porcelain)" ]; then
        echo "applecat.core has changes of yours. Undo them, or put its commit in tools/core.txt." >&2
        exit 1
    fi
    git -C applecat.core fetch --quiet --depth 1 origin "$core"
    git -C applecat.core checkout --quiet --detach FETCH_HEAD
fi
# Every time, for when it was stopped halfway before. It asks for nothing when all is there.
git -C applecat.core submodule update --quiet --init --recursive --depth 1

rm -rf artifacts/packages artifacts/plugins
tool=applecat.core/tools/AppleCat.Pack
# Exactly the packages that the core names, by their content too.
dotnet restore $tool --locked-mode --verbosity quiet
dotnet build $tool --configuration Release --no-restore --verbosity quiet --nologo
for plugin in */*.csproj; do
    name=$(basename "$plugin" .csproj)
    dotnet publish "$plugin" --configuration Release --output "artifacts/plugins/$name" -p:DebugType=none --verbosity quiet --nologo
    # What AppleCat has already stays out, which is what the tool has too.
    find "artifacts/plugins/$name" -type f ! -name package.json | while read -r file; do
        [ -z "$(find $tool/bin/Release -name "$(basename "$file")" -print -quit)" ] || rm "$file"
    done
    find "artifacts/plugins/$name" -type f -name 'AppleCat.*.xml' -delete
    find "artifacts/plugins/$name" -type d -empty -delete
done
dotnet run --project $tool --configuration Release --no-build -- artifacts/packages artifacts/plugins/*
