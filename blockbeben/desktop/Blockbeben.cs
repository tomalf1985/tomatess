// Tomatess – self-installing Windows launcher.
// Run from anywhere: offers to install into %LOCALAPPDATA%\Programs\Tomatess,
// adds desktop + start menu shortcuts and an entry in "Apps & Features".
// Run from the install folder: opens the game in a chromeless Microsoft Edge window.
// Build with build.ps1 (uses the C# compiler that ships with Windows).
using System;
using System.Diagnostics;
using System.IO;
using System.Reflection;
using System.Windows.Forms;
using Microsoft.Win32;

[assembly: AssemblyTitle("Tomatess")]
[assembly: AssemblyProduct("Tomatess")]
[assembly: AssemblyDescription("Tomatess – Fallende-Blöcke-Spiel mit Explosionen")]
[assembly: AssemblyVersion("1.1.0.0")]
[assembly: AssemblyFileVersion("1.1.0.0")]

static class App
{
    const string Name = "Tomatess";
    const string UninstallKey = @"Software\Microsoft\Windows\CurrentVersion\Uninstall\Tomatess";

    static string InstallDir { get { return Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "Programs", Name); } }
    static string InstalledExe { get { return Path.Combine(InstallDir, Name + ".exe"); } }
    static string DesktopLink { get { return Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.DesktopDirectory), Name + ".lnk"); } }
    static string StartLink { get { return Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.Programs), Name + ".lnk"); } }

    [STAThread]
    static void Main(string[] args)
    {
        Application.EnableVisualStyles();
        try
        {
            if (args.Length > 0 && args[0].Equals("/uninstall", StringComparison.OrdinalIgnoreCase)) { Uninstall(); return; }

            string self = Path.GetFullPath(Assembly.GetExecutingAssembly().Location);
            if (!self.Equals(Path.GetFullPath(InstalledExe), StringComparison.OrdinalIgnoreCase)) { Install(self); return; }

            Launch();
        }
        catch (Exception e)
        {
            MessageBox.Show("Da ist etwas schiefgelaufen:\n\n" + e.Message, Name, MessageBoxButtons.OK, MessageBoxIcon.Error);
        }
    }

    static void Install(string self)
    {
        bool update = File.Exists(InstalledExe);
        string q = update
            ? "Tomatess ist schon installiert. Auf diese Version aktualisieren?"
            : "Tomatess auf diesem PC installieren?\n\nEs kommt eine Verknüpfung auf den Desktop und ins Startmenü.";
        if (MessageBox.Show(q, Name + " – Installation", MessageBoxButtons.YesNo, MessageBoxIcon.Question) != DialogResult.Yes) return;

        Directory.CreateDirectory(InstallDir);
        File.Copy(self, InstalledExe, true);
        WriteGame();
        Shortcut(DesktopLink);
        Shortcut(StartLink);

        using (RegistryKey k = Registry.CurrentUser.CreateSubKey(UninstallKey))
        {
            k.SetValue("DisplayName", Name);
            k.SetValue("DisplayIcon", InstalledExe);
            k.SetValue("DisplayVersion", "1.1.0");
            k.SetValue("Publisher", Name);
            k.SetValue("InstallLocation", InstallDir);
            k.SetValue("UninstallString", "\"" + InstalledExe + "\" /uninstall");
            k.SetValue("NoModify", 1, RegistryValueKind.DWord);
            k.SetValue("NoRepair", 1, RegistryValueKind.DWord);
        }

        MessageBox.Show("Fertig! Tomatess startet jetzt.\n\nSpäter findest du es auf dem Desktop und im Startmenü.", Name, MessageBoxButtons.OK, MessageBoxIcon.Information);
        Process.Start(InstalledExe);
    }

    static void Uninstall()
    {
        if (MessageBox.Show("Tomatess wirklich deinstallieren? Rekorde und Bestenliste auf diesem PC gehen dabei verloren.", Name,
            MessageBoxButtons.YesNo, MessageBoxIcon.Question) != DialogResult.Yes) return;

        foreach (string l in new[] { DesktopLink, StartLink }) if (File.Exists(l)) File.Delete(l);
        Registry.CurrentUser.DeleteSubKeyTree(UninstallKey, false);

        // The running exe cannot delete itself: let a short-lived cmd remove the folder after we exit.
        ProcessStartInfo p = new ProcessStartInfo("cmd.exe",
            "/c ping 127.0.0.1 -n 3 > nul & rmdir /s /q \"" + InstallDir + "\"");
        p.CreateNoWindow = true;
        p.UseShellExecute = false;
        Process.Start(p);
        MessageBox.Show("Tomatess wurde entfernt.", Name, MessageBoxButtons.OK, MessageBoxIcon.Information);
    }

    static string WriteGame()
    {
        string html = Path.Combine(InstallDir, "index.html");
        using (Stream s = Assembly.GetExecutingAssembly().GetManifestResourceStream("index.html"))
        using (FileStream f = File.Create(html)) s.CopyTo(f);
        return html;
    }

    static void Launch()
    {
        string html = WriteGame();
        string url = new Uri(html).AbsoluteUri;
        string edge = FindEdge();
        if (edge == null) { Process.Start(html); return; }   // fall back to the default browser

        string data = Path.Combine(InstallDir, "data");
        Process.Start(edge, "--app=\"" + url + "\" --user-data-dir=\"" + data + "\"" +
            " --no-first-run --no-default-browser-check --autoplay-policy=no-user-gesture-required --window-size=920,1000");
    }

    static string FindEdge()
    {
        foreach (RegistryKey root in new[] { Registry.CurrentUser, Registry.LocalMachine })
        {
            using (RegistryKey k = root.OpenSubKey(@"Software\Microsoft\Windows\CurrentVersion\App Paths\msedge.exe"))
            {
                string p = k == null ? null : k.GetValue("") as string;
                if (!string.IsNullOrEmpty(p) && File.Exists(p)) return p;
            }
        }
        foreach (Environment.SpecialFolder f in new[] { Environment.SpecialFolder.ProgramFilesX86, Environment.SpecialFolder.ProgramFiles })
        {
            string p = Path.Combine(Environment.GetFolderPath(f), @"Microsoft\Edge\Application\msedge.exe");
            if (File.Exists(p)) return p;
        }
        return null;
    }

    static void Shortcut(string lnk)
    {
        Type t = Type.GetTypeFromProgID("WScript.Shell");
        object shell = Activator.CreateInstance(t);
        object sc = t.InvokeMember("CreateShortcut", BindingFlags.InvokeMethod, null, shell, new object[] { lnk });
        Type st = sc.GetType();
        st.InvokeMember("TargetPath", BindingFlags.SetProperty, null, sc, new object[] { InstalledExe });
        st.InvokeMember("WorkingDirectory", BindingFlags.SetProperty, null, sc, new object[] { InstallDir });
        st.InvokeMember("IconLocation", BindingFlags.SetProperty, null, sc, new object[] { InstalledExe + ",0" });
        st.InvokeMember("Description", BindingFlags.SetProperty, null, sc, new object[] { "Tomatess spielen" });
        st.InvokeMember("Save", BindingFlags.InvokeMethod, null, sc, null);
    }
}
