// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Tests.Shared;
using WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// WHAT STANDARD ERROR SAYS OF THE ROLLBACK THAT A FATAL STATUS BRINGS (§2023:14.6.13.1.3 GR8: <i>"a ROLLBACK statement is executed unconditionally"</i>). The '30' of a COMMIT that was refused
/// before its decision has one that takes the changes back. The '30' of a COMMIT that was decided, and whose records the host did not take, has one that takes nothing back (§2023:14.9.36.4 GR3:
/// the state <i>"at the execution of the last COMMIT statement"</i>, which is this one), and the report may not say that it does.
/// </summary>
[Collection(CilConsoleCollection.Name)]
public sealed class FatalRollbackReportTests
{
    private const string F = "F";

    [Theory]
    [InlineData(false, "the changes since the last COMMIT are taken back", "C1")]
    [InlineData(true, "the last COMMIT stands, nothing was changed after it", "C1X1")]
    public void The_report_says_what_the_rollback_does(bool isDecided, string expected, string records)
    {
        string dir = ScratchDirectory.Create("frr-"), file = Path.Combine(dir, "f.dat");
        var errors = new StringWriter { NewLine = "\n" };
        TextWriter saved = Console.Error;
        Console.SetError(errors);
        try
        {
            File.WriteAllText(file, "C1", Encoding.Latin1);
            bool refuses = false;
            var medium = new FaultHostMedium
            {
                BeforeOperation = op =>
                {
                    if (refuses && op.StartsWith("write ", StringComparison.Ordinal) && op.EndsWith("f.dat", StringComparison.Ordinal) == isDecided)
                        throw new IOException($"the test medium refuses {op}");
                },
            };
            var files = new FileRegistry { Medium = medium };
            files.Registration.Register(F, file, recordWidth: 2, lineSequential: false, optional: false, varyMin: -1, varyMax: -1, edition: 2023);
            var unit = new RunUnit();
            var control = new TransactionControl(files, unit.Modules, unit.SortFiles, unit.Exceptions);
            control.Activate(this, [F], () => [], _ => true);
            files.OpenStatic(F, FileOpenMode.Extend);
            Assert.Equal("00", files.Status(F));
            Assert.Equal("00", files.WriteShared(F, TransferRecord.Undivided("X1"), -1, FileRecordLock.None, FileRetryKind.None, 0, page: null));
            refuses = true;
            Assert.Equal(F, control.Commit());
            Assert.Equal("30", control.RollbackDueOnFatal(F, checkingEnabled: false));
            control.RollbackOnFatal(F, "30");
            refuses = false;
            files.CloseAll();

            string said = Assert.Single(errors.ToString().Split('\n'), l => l.Contains("is a fatal exception condition", StringComparison.Ordinal));
            Assert.Contains(expected, said, StringComparison.Ordinal);
            Assert.Equal(records, File.ReadAllText(file, Encoding.Latin1));
        }
        finally
        {
            Console.SetError(saved);
            ScratchDirectory.Remove(dir);
        }
    }

    /// <summary>The implicit COMMIT of a run unit that ends normally is refused: the report has the I-O status and the name of the file as the program has it.</summary>
    [Fact]
    public void The_report_of_a_refused_implicit_commit_has_the_status_and_the_file()
    {
        string dir = ScratchDirectory.Create("frr-"), file = Path.Combine(dir, "f.dat");
        var errors = new StringWriter { NewLine = "\n" };
        TextWriter saved = Console.Error;
        Console.SetError(errors);
        try
        {
            File.WriteAllText(file, "C1", Encoding.Latin1);
            var files = new FileRegistry
            {
                Medium = new FaultHostMedium { BeforeOperation = op => { if (op.StartsWith("write ", StringComparison.Ordinal)) throw new IOException($"the test medium refuses {op}"); } },
            };
            files.Registration.Register("PROGRAM::F", file, recordWidth: 2, lineSequential: false, optional: false, varyMin: -1, varyMax: -1, edition: 2023);
            files.Transactions.RegisterCommitControl("PROGRAM::F");
            files.OpenStatic("PROGRAM::F", FileOpenMode.Extend);
            Assert.Equal("00", files.WriteShared("PROGRAM::F", TransferRecord.Undivided("X1"), -1, FileRecordLock.None, FileRetryKind.None, 0, page: null));
            files.CloseAll();

            string said = Assert.Single(errors.ToString().Split('\n'), l => l.Contains("the implicit COMMIT", StringComparison.Ordinal));
            Assert.Contains(" failed with I-O status 30 on file F: ", said, StringComparison.Ordinal);
            Assert.Equal("C1", File.ReadAllText(file, Encoding.Latin1));
        }
        finally
        {
            Console.SetError(saved);
            ScratchDirectory.Remove(dir);
        }
    }
}
