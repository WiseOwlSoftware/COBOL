// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend;

/// <summary>⛔ NO C# EMITTER STATES A <c>NumProfile</c> OF ITS OWN (kb/Work PB6857). <c>CallEmitter.ValueMeta</c> wrote one for a literal CALL
/// argument (member names, enum spellings, the sign-encoding rule) beside <see cref="PicInfo.ProfileValues"/>, so a member the list gained
/// reached every item's profile but not a literal argument's. The sources of the Lowering and C# back-end projects hold no
/// <c>new NumProfile</c> in code: they ask <see cref="PicInfo.ProfileInitializer"/>, the one statement <c>NumProfileStatementDriftTests</c>
/// holds to the runtime's members.</summary>
[Trait("Sweep", "tree")]
public sealed class NumProfileEmitterSourcesDriftTests
{
    [Fact]
    public void NoEmitterWritesItsOwnNumProfileInitializer()
    {
        var offenders = new[] { "WiseOwl.Cobol.Lowering", "WiseOwl.Cobol.Backend.CSharp" }
            .SelectMany(project => Directory.EnumerateFiles(TestRepo.Src(project), "*.cs", SearchOption.AllDirectories))
            .Where(file => !file.Contains($"{Path.DirectorySeparatorChar}obj{Path.DirectorySeparatorChar}", StringComparison.Ordinal))
            .SelectMany(file => File.ReadLines(file).Select((line, i) => (file, line, n: i + 1)))
            .Where(l => l.line.Contains("new NumProfile", StringComparison.Ordinal) && !l.line.TrimStart().StartsWith("//", StringComparison.Ordinal))
            .Select(l => $"{Path.GetFileName(l.file)}:{l.n}")
            .ToList();
        Assert.True(offenders.Count == 0, "an emitter states its own NumProfile; use PicInfo.ProfileInitializer: " + string.Join(", ", offenders));
    }
}
