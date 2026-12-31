// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>How the statement log of a real file is written: through a view where the host promises that a flush writes it, with calls elsewhere (<see cref="HandlePageMedium.Map"/>). Windows promises it for
/// the views of the process that flushes, and says nothing of another's.</summary>
public sealed class LogFormTests
{
    [Theory]
    [InlineData(true)]
    [InlineData(false)]
    public void On_Windows_the_log_of_a_file_others_may_have_open_is_written_with_calls(bool othersToo)
    {
        string path = FileHarness.Tmp("form");
        try
        {
            using var stream = new FileStream(path, FileMode.CreateNew, FileAccess.ReadWrite, FileShare.ReadWrite);
            stream.SetLength(1 << 16);
            var medium = new HandlePageMedium(stream.SafeFileHandle, othersToo);
            using var view = medium.Map(0, 1 << 16, storedFrom: 1 << 16);
            using var alone = new HandlePageMedium(stream.SafeFileHandle).Map(0, 1 << 16, storedFrom: 1 << 16);
            // Whether this disk is one of those that are mapped at all, a file held alone tells.
            Assert.Equal(alone is not null && !(othersToo && OperatingSystem.IsWindows()), view is not null);
        }
        finally { FileHarness.TryDelete(path); }
    }
}
