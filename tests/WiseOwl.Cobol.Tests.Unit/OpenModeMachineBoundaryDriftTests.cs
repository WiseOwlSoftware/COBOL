// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection;
using System.Text.RegularExpressions;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE OPEN MODE HAS ONE HOME, <see cref="OpenModeMachine"/>, AND ITS LOGIC-ERROR STATUSES ONE TABLE (kb/Work PB2335;
/// docs/rearchitecture/DESIGN-architecture-review.md §8.3, the <c>FileConnector</c> row).
/// <para>The extract moved the open-mode state out of <see cref="FileConnector"/>: whether the connector is open, the mode it is
/// open in or an OPEN attempts, and the USE-declarative statement mode. <see cref="OpenModeMachine.Transition"/> is the one
/// table of ISO §2023:9.1.13.7 GR1, GR2, GR7, GR8 and GR9, which the READ, START, WRITE, REWRITE and DELETE guards of every
/// organization, the OPEN and CLOSE of the base and the registry's CLOSE, UNLOCK and DELETE FILE ask. Four things keep
/// that true:</para>
/// <list type="bullet">
/// <item>no connector type declares an open-mode field of its own;</item>
/// <item>no runtime source outside the table decides one of its statuses (the WRITE guards were four copies of item 8);</item>
/// <item>the machine sets no I-O status: the connector assigns what it answers;</item>
/// <item>the table answers each cell as §2023:9.1.13.7 states it.</item>
/// </list>
/// </summary>
public sealed class OpenModeMachineBoundaryDriftTests
{
    private const BindingFlags AllInstance = BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.DeclaredOnly;

    private static readonly Type[] Connectors =
        [typeof(FileConnector), typeof(KeyedConnector), typeof(SequentialConnector), typeof(RelativeConnector), typeof(IndexedConnector)];

    [Fact]
    public void NoConnector_DeclaresAnOpenModeFieldOfItsOwn()
    {
        var offenders = Connectors
            .SelectMany(t => t.GetFields(AllInstance).Select(f => (Type: t, Field: f)))
            .Where(x => x.Field.FieldType == typeof(FileOpenMode) || x.Field.FieldType == typeof(FileOpenMode?)
                || x.Field.FieldType == typeof(bool) && Regex.IsMatch(x.Field.Name, @"(?i)openmode|modeknown"))
            .Select(x => $"{x.Type.Name}.{x.Field.Name}")
            .ToList();
        Assert.True(offenders.Count == 0,
            "a connector declares open-mode state of its own; the open mode is OpenModeMachine's (kb/Work PB2335):\n  "
            + string.Join("\n  ", offenders));
        Assert.Single(typeof(FileConnector).GetFields(AllInstance), f => f.FieldType == typeof(OpenModeMachine));
    }

    /// <summary>A §2023:9.1.13.7 open-mode logic-error status named in code: the table's answers, which only the table writes.</summary>
    private static readonly Regex OpenModeStatus = new(
        @"\bFileStatusCode\.(FileAlreadyOpen|FileNotOpen|ReadNotOpenForInput|WriteNotOpenForOutput|DeleteRewriteNotOpenForIO)\b",
        RegexOptions.Compiled);

    /// <summary>The lines outside the table that name one of its statuses for another reason, each with that reason: none of them
    /// decides an open-mode precondition.</summary>
    private static readonly (string File, string Line, string Reason)[] NotAnOpenModeRule =
    [
        ("FileRegistry.cs", "string refusal = !c.SharingFacilityInEffect ? FileStatusCode.FileAlreadyOpen",
            "§1985:VII.1.3.5's '41' for a second connector's OPEN of a physical file the run unit holds open (kb/Work PB6161): a sharing "
            + "refusal of ANOTHER connector, which is not open"),
        ("SequentialConnector.cs", "if (_writer is null && !FileRemovedByRollback) return Status = FileStatusCode.WriteNotOpenForOutput;",
            "the connector is open in the output or extend mode (the table answered first) but holds no writer"),
        ("SequentialConnector.cs", "if (_reader is null) return ReadUnsuccessful(FileStatusCode.ReadNotOpenForInput);",
            "the connector is open in the input or I-O mode (the guard answered first) but holds no reader"),
    ];

    [Fact]
    public void OnlyTheTable_DecidesAnOpenModeLogicError()
    {
        string dir = TestRepo.Src("WiseOwl.Cobol.Runtime", "IO");
        var files = Directory.GetFiles(dir, "*.cs", SearchOption.AllDirectories);
        Assert.True(files.Length > 40, $"the scan found only {files.Length} runtime I-O files");
        var offenders = new List<string>();
        var allowedSeen = new HashSet<string>();
        foreach (string path in files)
        {
            string name = Path.GetFileName(path);
            if (name is "OpenModeMachine.cs" or "FileStatusCode.cs") continue;
            foreach (var (line, i) in File.ReadLines(path).Select((l, i) => (l, i)))
            {
                string code = line.TrimStart();
                if (code.StartsWith("//", StringComparison.Ordinal) || !OpenModeStatus.IsMatch(code)) continue;
                var allowed = NotAnOpenModeRule.FirstOrDefault(a => a.File == name && code.Contains(a.Line, StringComparison.Ordinal));
                if (allowed.File is not null) { allowedSeen.Add(allowed.Line); continue; }
                offenders.Add($"{name}:{i + 1}: {code}");
            }
        }
        Assert.True(offenders.Count == 0,
            "an open-mode logic error is decided by hand; ask OpenModeMachine.Transition (ISO §2023:9.1.13.7):\n  "
            + string.Join("\n  ", offenders));
        var stale = NotAnOpenModeRule.Where(a => !allowedSeen.Contains(a.Line)).Select(a => $"{a.File}: {a.Line}").ToList();
        Assert.True(stale.Count == 0, "an allowance names a line that is gone; delete it:\n  " + string.Join("\n  ", stale));
    }

    [Fact]
    public void TheMachine_SetsNoIoStatus()
    {
        string text = File.ReadAllText(TestRepo.Src("WiseOwl.Cobol.Runtime", "IO", "OpenModeMachine.cs"));
        Assert.Contains("public string? Transition(FileOperation operation) => operation switch", text);
        Assert.DoesNotMatch(new Regex(@"\bStatus\s*=[^=>]|\bSetStatus\(|\bSetIoCondition\("), text);
    }

    /// <summary>Each cell of the §2023:9.1.13.7 table: the connector not open, then open in each mode. Expected values are
    /// the items' own: item 1 '41' (OPEN, DELETE FILE in an open mode), item 2 '42' (CLOSE, UNLOCK not in an open mode),
    /// item 7 '47' (READ, START not open in the input or I-O mode), item 8 '48' (WRITE: a) not extend or output under the
    /// sequential access mode, b) not I-O or output under the dynamic or random access mode), item 9 '49' (REWRITE,
    /// DELETE RECORD not open in the I-O mode). Null means the operation may proceed.</summary>
    [Theory]
    //               operation                                    closed  Input   Output  Extend  IO
    [InlineData(nameof(FileOperation.Open),                       null,   "41",   "41",   "41",   "41")]
    [InlineData(nameof(FileOperation.DeleteFile),                 null,   "41",   "41",   "41",   "41")]
    [InlineData(nameof(FileOperation.Close),                      "42",   null,   null,   null,   null)]
    [InlineData(nameof(FileOperation.Unlock),                     "42",   null,   null,   null,   null)]
    [InlineData(nameof(FileOperation.Read),                       "47",   null,   "47",   "47",   null)]
    [InlineData(nameof(FileOperation.Start),                      "47",   null,   "47",   "47",   null)]
    [InlineData(nameof(FileOperation.WriteSequentialAccess),      "48",   "48",   null,   null,   "48")]
    [InlineData(nameof(FileOperation.WriteRandomOrDynamicAccess), "48",   "48",   null,   "48",   null)]
    [InlineData(nameof(FileOperation.Rewrite),                    "49",   "49",   "49",   "49",   null)]
    [InlineData(nameof(FileOperation.DeleteRecord),               "49",   "49",   "49",   "49",   null)]
    public void TheTable_AnswersEachCellAsTheStandardStatesIt(string operation, string? closed, string? input, string? output,
        string? extend, string? io)
    {
        var op = Enum.Parse<FileOperation>(operation);
        var machine = new OpenModeMachine();
        Assert.Equal(closed, machine.Transition(op));
        foreach (var (mode, expected) in new[] { (FileOpenMode.Input, input), (FileOpenMode.Output, output),
                     (FileOpenMode.Extend, extend), (FileOpenMode.IO, io) })
        {
            machine.Attempt(mode);
            Assert.Equal(closed, machine.Transition(op));   // an OPEN attempting the mode has not opened the connector
            machine.Settle(opened: true);
            Assert.Equal(expected, machine.Transition(op));
            machine.Closed();
            Assert.Equal(closed, machine.Transition(op));
        }
    }

    [Fact]
    public void TheTable_HasARowForEveryOperation()
    {
        var machine = new OpenModeMachine();
        foreach (var op in Enum.GetValues<FileOperation>())
            _ = machine.Transition(op);   // an operation without a row throws UnreachableException
        Assert.Equal(10, Enum.GetValues<FileOperation>().Length);
    }
}
