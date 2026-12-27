#!/bin/sh
#
# Makes a package of every plugin here, in artifacts/packages. It needs git and the .NET 11 SDK, and
# gets AppleCat's core the first time.
set -eu
cd "$(dirname "$0")/.."

if [ ! -d applecat.core ]; then
    git clone --quiet --depth 1 --recurse-submodules --shallow-submodules https://github.com/CatsAreCool710/applecat.core
fi

rm -rf artifacts
tool=applecat.core/tools/AppleCat.Pack
dotnet build $tool --configuration Release --verbosity quiet --nologo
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
