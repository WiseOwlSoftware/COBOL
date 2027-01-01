// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Diagnostics;
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Runtime.IO.Sharing;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// Whether a transaction's directory is beside a file, as a connector that has the file open asks at every fill (<see cref="LogDirectory"/>): what others make or remove is seen by the next
/// question, on a host that counts the changes of the folder (<see cref="FolderNamesWatch"/>) and on one that is asked each time.
/// </summary>
public sealed class LogDirectoryTests : IDisposable
{
    private readonly string _folder = Directory.CreateTempSubdirectory("wolk-logdir-").FullName;

    /// <inheritdoc/>
    public void Dispose() => Directory.Delete(_folder, recursive: true);

    private string FileNamed(string name)
    {
        string path = Path.Combine(_folder, name);
        File.WriteAllText(path, "AAAA");
        return path;
    }

    /// <summary>The question has been asked often enough that the host counts for it, where it can.</summary>
    private static LogDirectory AskedBefore(string file)
    {
        var directory = new LogDirectory(file);
        for (int i = 0; i < 3; i++) Assert.False(directory.Exists());
        return directory;
    }

    private static void InAnotherProcess(string command)
    {
        var start = OperatingSystem.IsWindows()
            ? new ProcessStartInfo("cmd.exe") { Arguments = $"/d /c {command}" }
            : new ProcessStartInfo("/bin/sh") { ArgumentList = { "-c", command } };
        using var process = Process.Start(start)!;
        process.WaitForExit();
        Assert.Equal(0, process.ExitCode);
    }

    [Fact]
    public void A_directory_that_another_process_makes_or_removes_is_seen_by_the_next_question()
    {
        string file = FileNamed("F");
        using var directory = AskedBefore(file);
        for (int i = 0; i < 5; i++)
        {
            InAnotherProcess($"mkdir \"{directory.FullName}\"");
            Assert.True(directory.Exists());
            Assert.True(directory.Exists());
            InAnotherProcess($"rmdir \"{directory.FullName}\"");
            Assert.False(directory.Exists());
            Assert.False(directory.Exists());
        }
    }

    /// <summary>Each of the files in one folder learns of its own directory, though another has asked since it was made.</summary>
    [Fact]
    public void Files_in_one_folder_do_not_take_the_change_from_each_other()
    {
        var all = Enumerable.Range(0, 40).Select(i => AskedBefore(FileNamed($"F{i}"))).ToArray();
        if (OperatingSystem.IsWindows()) Assert.Equal(1, FoldersWatchedOf(all));
        for (int made = 0; made < all.Length; made += 7)
        {
            Directory.CreateDirectory(all[made].FullName);
            for (int i = all.Length - 1; i >= 0; i--) Assert.Equal(i % 7 == 0 && i <= made, all[i].Exists());
        }
        foreach (var one in all) one.Dispose();
    }

    [System.Runtime.Versioning.SupportedOSPlatform("windows")]
    private int FoldersWatchedOf(LogDirectory[] all)
    {
        using var first = FolderNamesWatch.Of(_folder);
        using var second = FolderNamesWatch.Of(_folder);
        Assert.NotNull(first);   // the temporary folder of a test machine is on an NTFS or ReFS volume of its own
        Assert.NotEmpty(all);
        return ReferenceEquals(first, second) ? 1 : 2;
    }

    /// <summary>Folders that others make in the same place are no answer, and each makes the host be asked for the directory once more at the most.</summary>
    [Fact]
    public void Other_folders_change_nothing_and_are_counted_once_each()
    {
        string file = FileNamed("F");
        using var directory = AskedBefore(file);
        long before = OperatingSystem.IsWindows() ? CountNow() : 0;
        for (int i = 0; i < 200; i++)
        {
            Directory.CreateDirectory(Path.Combine(_folder, $"other{i}"));
            Assert.False(directory.Exists());
        }
        for (int i = 0; i < 1000; i++)
        {
            File.WriteAllText(Path.Combine(_folder, "traffic"), "x");   // files are no folders
            Assert.False(directory.Exists());
        }
        if (OperatingSystem.IsWindows()) Assert.InRange(CountNow() - before, 1, 400);
        Directory.CreateDirectory(directory.FullName);
        Assert.True(directory.Exists());
    }

    [System.Runtime.Versioning.SupportedOSPlatform("windows")]
    private long CountNow()
    {
        using var watch = FolderNamesWatch.Of(_folder);
        return watch!.Count()!.Value;
    }

    /// <summary>The folder can be renamed and removed while the question is asked, and has the answer of its path then.</summary>
    [Fact]
    public void The_folder_around_it_can_be_renamed_and_removed()
    {
        string inner = Path.Combine(_folder, "inner"), away = Path.Combine(_folder, "away");
        Directory.CreateDirectory(inner);
        using var directory = AskedBefore(Path.Combine(inner, "F"));
        Directory.Move(inner, away);
        Assert.False(directory.Exists());
        Directory.Move(away, inner);
        Directory.CreateDirectory(directory.FullName);
        Assert.True(directory.Exists());
        Directory.Delete(inner, recursive: true);
        Assert.False(directory.Exists());
        Assert.False(directory.Exists());
        Assert.False(Directory.Exists(inner));
    }

    /// <summary>The folder goes and another gets its name: the directory is looked for in that one.</summary>
    [Fact]
    public void A_folder_that_takes_the_name_of_the_one_before_is_looked_into()
    {
        string inner = Path.Combine(_folder, "inner");
        Directory.CreateDirectory(inner);
        using var directory = AskedBefore(Path.Combine(inner, "F"));
        Directory.Delete(inner);
        Assert.False(directory.Exists());
        Directory.CreateDirectory(directory.FullName);   // and the folder around it
        Assert.True(directory.Exists());
    }

    /// <summary>The last connector that asks lets go of the folder.</summary>
    [Fact]
    public void Nothing_is_watched_once_nobody_asks()
    {
        if (!OperatingSystem.IsWindows()) return;
        string file = FileNamed("F");
        AskedBefore(file).Dispose();
        using var one = FolderNamesWatch.Of(_folder)!;
        Directory.CreateDirectory(Path.Combine(_folder, "other"));
        Assert.Equal(1, one.Count());   // a watch begun now: the one before was given back
    }
}
