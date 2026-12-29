# My plugin for AppleCat

A plugin for [AppleCat](https://github.com/CatsAreCool710/applecat.windows), an accessible IRC client. Write here what yours does.

If a script can do the same, [start with a script](https://github.com/CatsAreCool710/applecat-script-template): it is smaller, safer and works on every system. A plugin is a program that can do anything.

## Starting

You need git and the .NET 11 SDK.

1. Choose **Use this template** on GitHub, then **Create a new repository**. This makes a copy of your own.
2. Clone it, and give the plugin a name (on Windows, in Git Bash):

   ```sh
   tools/rename.sh CatFacts
   ```

3. Say what it does in `package.json`: `about`, `author` and `license`. Change `README.md` and `CHANGELOG.md` beside it, and this page too. Every plugin that others get needs its own.

## Trying it

```sh
tools/pack.sh
```

This gets AppleCat's core the first time, builds the plugin, and makes `artifacts/packages/CatFacts.applecat`. Open that file, or type `/plugin install FILE` in AppleCat. A newer version takes the place of the older one and keeps its settings.

The example adds `/greeting ann`, a setting for what that says, **Greet** in the menu of a nick, and a setting for each channel that tells you who joins.

## Writing it

[Writing a plugin](https://github.com/CatsAreCool710/applecat.core/blob/dev/docs/plugins.md) has what a plugin can do, when a script is better, and what goes wrong most often. Settings, lists, pages and questions come from AppleCat, so they work with a screen reader and look right on every system without more work.

- Code for one system goes behind `OperatingSystem.IsWindows()` and the like. If the plugin only works on some, name them in `package.json`: `"systems": ["windows"]`.
- **Variables** have the name of the plugin in front, such as `$myplugin.greeted`, so that no two plugins have the same. `VariableSpace` sets another name.
- **Counts, times and units** come from `Phrases` and `Units`, which say them as AppleCat does.
- **A key for a site** comes from `AddKey`. Your command then has `signin` and `signout`. Never ask for a password.
- **`apps`** says that it works in the desktop version of AppleCat, `gui`, and in the one for terminals, `cli`. Leave one out when it makes no sense there.
- **`needs`** is the oldest AppleCat that it works with. The guide says what came with which `API` number.
- Raise `version` with every change, and say what is new in `changes` and in `CHANGELOG.md`. People see it before they update.
- **Keep the names** of settings, variables and commands. People have them saved, and an update doesn't change that. [Changes that break things](https://github.com/CatsAreCool710/applecat-plugins/blob/dev/CONTRIBUTING.md#changes-that-break-things) tells what to do instead.
- **Try an update** over the version that people have, with settings changed there.
- `tools/core.txt` names the commit of [AppleCat's core](https://github.com/CatsAreCool710/applecat.core) that your plugin is built with. Put a newer one there when you want something new from it.

## Passing it on

On GitHub, every push makes the package: it is under **Actions**. A tag puts it in a release:

```sh
git tag v1.0.0
git push origin v1.0.0
```

To have your plugin under **Get more** in AppleCat, send it to [applecat-plugins](https://github.com/CatsAreCool710/applecat-plugins/blob/dev/CONTRIBUTING.md), with one plugin in each pull request.

## License

[GNU General Public License](LICENSE), version 3 or later. AppleCat's core has that license, so a plugin needs one that goes with it.
