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
if [ ${#name} -gt 64 ]; then
    echo "That name is too long. It can have 64 characters." >&2
    exit 1
fi
case "$(printf %s "$name" | tr '[:upper:]' '[:lower:]')" in
    # The last ones are folders of this repository. Packages go to artifacts, which git leaves out.
    data | con | prn | aux | nul | com[0-9] | lpt[0-9] | applecat | artifacts | bin | obj | tools)
        echo "Something else is called $name already. Choose another name." >&2
        exit 1
        ;;
esac
case "$name" in
    # Words of C#, which its code would take for something else.
    abstract | as | base | bool | break | byte | case | catch | char | checked | class | const | continue | decimal | default | \
        delegate | do | double | else | enum | event | explicit | extern | false | finally | fixed | float | for | foreach | goto | \
        if | implicit | in | int | interface | internal | is | lock | long | namespace | new | null | object | operator | out | \
        override | params | private | protected | public | readonly | ref | return | sbyte | sealed | short | sizeof | stackalloc | \
        static | string | struct | switch | this | throw | true | try | typeof | uint | ulong | unchecked | unsafe | ushort | \
        using | virtual | void | volatile | while)
        echo "$name is a word of C#. Begin it with a capital letter, or choose another name." >&2
        exit 1
        ;;
esac
if [ ! -d MyPlugin ] || [ -e "$name" ]; then
    echo "There is no MyPlugin to rename, or $name is there already." >&2
    exit 1
fi

space=$(printf %s "$name" | tr '[:upper:]' '[:lower:]')
for file in MyPlugin/MyPlugin.cs MyPlugin/package.json MyPlugin/README.md MyPlugin/CHANGELOG.md; do
    sed "s/MyPlugin/$name/g; s/myplugin/$space/g" "$file" >"$file.new"
    mv "$file.new" "$file"
done
mv MyPlugin/MyPlugin.cs "MyPlugin/$name.cs"
mv MyPlugin/MyPlugin.csproj "MyPlugin/$name.csproj"
mv MyPlugin "$name"
echo "It is $name now. Change what $name/package.json says about it, and both README files."
