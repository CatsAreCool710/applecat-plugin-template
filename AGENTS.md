# Notes for coding agents

Read [Writing a plugin](https://github.com/CatsAreCool710/applecat.core/blob/dev/docs/plugins.md) before you write one. If a script can do it, say so first.

- Nothing waits on the thread of the window: no `.Result`, `.Wait()` or `Thread.Sleep`.
- Build with `tools/pack.sh`, and leave nothing running.
- Write a failing test, or find a way to see the mistake, before you fix it.
- Try what people do and nobody expects: wrong words, two things at once, a lost connection, unloading.
- A `catch` around everything hides mistakes. Catch what you expect, and see that the good case works too.
- Never say that something was tried when it wasn't. Say what a person still has to try, such as how it sounds with a screen reader.
- Settings, variables, commands and choices keep their names once others have them.
- It says nothing to others unless the user asks, and never shows a key or password.
- Commit and push only when you are asked to.
