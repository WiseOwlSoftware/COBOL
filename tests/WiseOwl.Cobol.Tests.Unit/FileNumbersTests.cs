// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Host;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>The files on the machine of a <see cref="FaultHostMedium"/> stand in the order in which they were met, whatever numbers the host gives them (<see cref="FaultHostMedium.FileNumbers"/>).
/// What the host itself answers is the matter of <see cref="PhysicalFileIdentityDriftTests"/>.</summary>
public sealed class FileNumbersTests : IDisposable
{
    private readonly string _directory = ScratchDirectory.Create("file-numbers-");

    public void Dispose() => ScratchDirectory.Remove(_directory);

    private string At(string name) => Path.Combine(_directory, name);

    private PhysicalFileIdentity Make(FaultHostMedium medium, string name)
    {
        using var file = medium.OpenAuxiliary(At(name), FileMode.CreateNew, FileAccess.ReadWrite);
        return HostFile.IdentityOf(file.SafeFileHandle)!.Value;
    }

    private static void AssertBehind(PhysicalFileIdentity later, PhysicalFileIdentity earlier) =>
        Assert.True(PhysicalFileIdentity.Order(earlier, later) < 0, $"{later} does not stand behind {earlier}");

    [Fact]
    public void Files_stand_in_the_order_in_which_they_were_met()
    {
        _ = new FaultHostMedium.Machine();
        string[] names = [.. Enumerable.Range(0, 50).Select(static i => $"f{i}")];
        foreach (string name in names) File.WriteAllBytes(At(name), []);
        var met = names.Reverse().Select(n => HostFile.IdentityAt(At(n))!.Value).ToList();
        for (int i = 1; i < met.Count; i++) AssertBehind(met[i], met[i - 1]);
        Assert.Equal(met, names.Reverse().Select(n => HostFile.IdentityAt(At(n))!.Value));
    }

    [Fact]
    public void A_file_keeps_its_number_by_every_name_and_handle_and_when_it_is_moved()
    {
        var medium = new FaultHostMedium { On = new() };
        var file = Make(medium, "a");
        HardLink.Create(At("b"), At("a"));
        Assert.Equal(file, HostFile.IdentityAt(At("b")));
        medium.MoveFile(At("a"), At("c"));
        Assert.Equal(file, HostFile.IdentityAt(At("c")));
        using var held = medium.OpenAuxiliary(At("c"), FileMode.Open, FileAccess.ReadWrite);
        Assert.Equal(file, HostFile.IdentityOf(held.SafeFileHandle));
    }

    /// <summary>A host may give a file the number of one that was removed just before, and the same time of birth.</summary>
    [Fact]
    public void A_file_made_where_another_was_removed_stands_behind_all_others()
    {
        var medium = new FaultHostMedium { On = new() };
        var last = Make(medium, "other");
        for (int i = 0; i < 200; i++)
        {
            var made = Make(medium, "again");
            AssertBehind(made, last);
            last = made;
            medium.DeleteFile(At("again"));
        }
    }

    [Fact]
    public void A_file_whose_removal_a_power_failure_undoes_has_its_number()
    {
        var medium = new FaultHostMedium { On = new() };
        var file = Make(medium, "a");
        medium.SyncDirectory(_directory);
        medium.DeleteFile(At("a"));
        Assert.Null(HostFile.IdentityAt(At("a")));
        medium.FailPower();
        Assert.Equal(file, HostFile.IdentityAt(At("a")));
    }

    [Fact]
    public void Two_machines_have_no_identity_in_common()
    {
        File.WriteAllBytes(At("a"), []);
        _ = new FaultHostMedium.Machine();
        var one = HostFile.IdentityAt(At("a"));
        _ = new FaultHostMedium.Machine();
        Assert.NotEqual(one, HostFile.IdentityAt(At("a")));
    }
}
