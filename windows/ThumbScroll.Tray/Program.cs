using System.Windows.Forms;

namespace ThumbScroll.Tray;

/// <summary>
/// Tray app entry point — the Windows analogue of "install like a
/// keyboard": runs in the background, toggled from the tray icon, and
/// (once packaged) registered to start at login.
///
/// TODO: this wires up the tray icon shell only. The actual touchpad
/// input source (see <see cref="TouchpadListener"/>) and scroll
/// dispatch (see <see cref="SendInputScrollDispatcher"/>) are not yet
/// connected to this UI — see docs/ARCHITECTURE.md.
/// </summary>
internal static class Program
{
    [STAThread]
    private static void Main()
    {
        ApplicationConfiguration.Initialize();

        using var trayIcon = new NotifyIcon
        {
            Icon = SystemIcons.Application,
            Text = "ThumbScroll",
            Visible = true,
        };

        var menu = new ContextMenuStrip();
        var enabledItem = new ToolStripMenuItem("Enabled", null, null) { Checked = true, CheckOnClick = true };
        var exitItem = new ToolStripMenuItem("Exit");
        exitItem.Click += (_, _) => Application.Exit();
        menu.Items.Add(enabledItem);
        menu.Items.Add(new ToolStripSeparator());
        menu.Items.Add(exitItem);
        trayIcon.ContextMenuStrip = menu;

        Application.Run();
    }
}
