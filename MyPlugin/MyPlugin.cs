using AppleCat.Core;
using AppleCat.Core.Extensions;
using AppleCat.Irc.Session;

namespace MyPlugin;

/// <summary>
/// An example with one of each: settings, a command, a variable, something in a menu, and an event.
/// Everything here runs on the thread of the window, so leave long work to other threads.
/// </summary>
public sealed class Plugin : IPlugin
{
    private int _count;

    public void Start(Extension applecat)
    {
        ArgumentNullException.ThrowIfNull(applecat);

        // AppleCat calls it by its name. Set applecat.Title when people should see another one.

        // What /help plugin MyPlugin tells, beside the commands, settings and variables, which it knows by itself.
        applecat.Help = """
            Everyone in the channel sees the greeting.
            - `/greeting ann`: greets ann here
            - `/set MyPlugin.words Good morning,`: other words before the nick

            ## /greeting
            - `/greeting ann`: greets ann here

            ## words
            - `/set MyPlugin.words Hi`: greets with Hi
            """;

        // A setting. It has a place in AppleCat's settings, and /set changes it too.
        var words = applecat.AddSetting(new ExtensionSetting("words", "What /greeting says before the nick", "Hello"));

        // One that every channel has for itself.
        var watches = new ExtensionSetting("watches", "Tell me who joins", "off") { Kind = ExtensionSettingKind.Switch };
        applecat.AddConversationSetting(watches, where => where.Kind == ConversationKind.Channel);

        // A variable, for messages, aliases and scripts: $myplugin.greeted. Any thread can ask for it.
        applecat.AddVariable("greeted", "how many people you have greeted", () => Phrases.Count(_count, "person", "people"));

        // What the command and the menu below both do.
        async Task<bool> GreetAsync(Conversation where, string nick)
        {
            // In a server's window, nobody would get it.
            if (!where.IsTalk)
            {
                applecat.App.Announcer.Answer("There is nobody here to greet");
                return false;
            }

            var isSent = await applecat.TellAsync(where, $"{words()} {nick}");
            _count += isSent ? 1 : 0;
            return isSent;
        }

        // A command. Its result says whether it could be done.
        applecat.AddCommand("greeting", "NICK", "Greets someone in this buffer", call =>
        {
            // One nick, which never starts with a hyphen as an option does.
            if (call.Rest.Length == 0 || call.Rest[0] == '-' || call.Rest.Any(char.IsWhiteSpace))
            {
                call.App.Announcer.Answer("Usage: /greeting NICK");
                return Task.FromResult(false);
            }

            return GreetAsync(call.Conversation, call.Rest);
        });

        // Something in the menu of a nick. It doesn't type the command, since another plugin or script can have one with that name.
        applecat.AddAction(new ExtensionAction("greet", "Greet", target => _ = GreetAsync(target.Conversation!, target.Nick))
        {
            Place = ActionPlace.Nick,
            IsFor = target => target.Conversation is not null && target.Nick.Length > 0,
        });

        // An event. Return it as it is, or changed. Old ones come again with the history, and aren't news.
        applecat.OnEvent<JoinedEvent>((network, joined) =>
        {
            if (!joined.IsSelf && !joined.IsHistory && network.Find(joined.Channel) is { } channel && applecat.Read(watches, channel) == "on")
            {
                applecat.App.Announcer.Hint($"{joined.User.Nick} joined {channel.Name}");
            }

            return joined;
        });
    }
}
