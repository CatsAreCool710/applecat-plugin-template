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
        applecat.Title = "My plugin";

        // A setting. It has a place in AppleCat's settings, and /set changes it too.
        var words = applecat.AddSetting(new ExtensionSetting("words", "What /greeting says before the nick", "Hello"));

        // One that every channel has for itself.
        var watches = new ExtensionSetting("watches", "Tell me who joins", "off") { Kind = ExtensionSettingKind.Switch };
        applecat.AddConversationSetting(watches, where => where.Kind == ConversationKind.Channel);

        // A variable, for messages, aliases and scripts: $myplugin.greeted. Any thread can ask for it.
        applecat.AddVariable("greeted", "how many people you have greeted", () => Phrases.Count(_count, "person", "people"));

        // A command. Its result says whether it could be done.
        applecat.AddCommand("greeting", "NICK", "Greets someone in this conversation", async call =>
        {
            if (call.Rest.Length == 0)
            {
                call.App.Announcer.Answer("Usage: /greeting NICK");
                return false;
            }

            // Not from a server's window, where nobody would get it.
            var isSent = await call.TellAsync($"{words()} {call.Rest}") && call.Conversation.IsTalk;
            _count += isSent ? 1 : 0;
            return isSent;
        });

        // Something in the menu of a nick.
        applecat.AddAction(new ExtensionAction("greet", "Greet", target => _ = Commands.DoAsync(applecat.App, target.Conversation!, "/greeting " + target.Nick))
        {
            Place = ActionPlace.Nick,
            IsFor = target => target.Conversation is not null && target.Nick.Length > 0,
        });

        // An event. Return it as it is, or changed.
        applecat.OnEvent<JoinedEvent>((network, joined) =>
        {
            if (!joined.IsSelf && network.Find(joined.Channel) is { } channel && applecat.Read(watches, channel) == "on")
            {
                applecat.App.Announcer.Hint($"{joined.User.Nick} joined {channel.Name}");
            }

            return joined;
        });
    }
}
