using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Reflection;
using System.Windows.Forms;

[assembly: AssemblyTitle("ZYX Browser")]
[assembly: AssemblyProduct("ZYX Browser")]
[assembly: AssemblyVersion("0.1.0.0")]

static class Program
{
    [STAThread]
    static int Main(string[] args)
    {
        string baseDir = AppDomain.CurrentDomain.BaseDirectory;
        string[] candidates = {
            baseDir,
            Path.Combine(baseDir, "ZYX Browser", "dist", "ZYX-Browser-Portable")
        };

        string runtimeRoot = null;
        foreach (string dir in candidates)
        {
            if (File.Exists(Path.Combine(dir, "app", "firefox.exe")))
            {
                runtimeRoot = dir;
                break;
            }
        }

        if (runtimeRoot == null)
        {
            MessageBox.Show(
                "Browser runtime not found. Run scripts\\build-portable.ps1 first.",
                "ZYX Browser",
                MessageBoxButtons.OK,
                MessageBoxIcon.Error
            );
            return 1;
        }

        string appDir = Path.Combine(runtimeRoot, "app");
        string ffExe = Path.Combine(appDir, "firefox.exe");
        string profileDir = Path.Combine(runtimeRoot, "profile");

        var cmdArgs = new List<string>
        {
            "-profile",
            QuoteArg(profileDir),
            "-no-remote"
        };

        foreach (string a in args)
        {
            cmdArgs.Add(QuoteArg(a));
        }

        Process.Start(new ProcessStartInfo
        {
            FileName = ffExe,
            Arguments = string.Join(" ", cmdArgs),
            WorkingDirectory = appDir,
            UseShellExecute = false
        });

        return 0;
    }

    static string QuoteArg(string s)
    {
        return "\"" + s.Replace("\"", "\\\"") + "\"";
    }
}
