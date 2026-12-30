// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// The compiler's output directory, which a publish copies, carries the notices its bundled material requires (kb/Work
/// PB8010): the Unicode License asks that its notice "appear with all copies of the Data Files or Software", and the MIT
/// and BSD licenses of the bundled libraries ask the same of theirs.
/// </summary>
public sealed class ThirdPartyNoticesTests
{
    private static readonly string Output = Path.GetDirectoryName(TestRepo.CobolCommand)!;

    private static string Notices => File.ReadAllText(Path.Combine(Output, "THIRD-PARTY-NOTICES.txt")).ReplaceLineEndings("\n");

    [Fact]
    public void EveryBundledLibrary_IsNamed()
    {
        string notices = Notices;
        string[] bundled = [.. Directory.GetFiles(Output, "*.dll").Select(f => Path.GetFileName(f))
            .Where(f => f != "cobol.dll" && !f.StartsWith("WiseOwl.", StringComparison.Ordinal))];
        Assert.NotEmpty(bundled);
        Assert.DoesNotContain(bundled, f => !notices.Contains(f, StringComparison.Ordinal));
    }

    [Fact]
    public void TheUnicodeLicense_IsWhole()
        => Assert.Contains(File.ReadAllText(TestRepo.At("data", "unicode", "LICENSE-UNICODE.txt")).ReplaceLineEndings("\n").Trim(), Notices, StringComparison.Ordinal);

    [Theory]
    [InlineData("LICENSE")]
    [InlineData("NOTICE")]
    public void TheCompilersOwnLicenseAndNotice_StandBesideTheCommand(string file)
        => Assert.Equal(File.ReadAllText(TestRepo.At(file)), File.ReadAllText(Path.Combine(Output, file)));
}
