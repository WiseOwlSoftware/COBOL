// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using WiseOwl.Cobol.Editions;
using System.Globalization;
using System.Security.Cryptography;
using System.Text;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Runtime.Values.Text;
using WiseOwl.Cobol.Tests.Shared;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using Microsoft.CodeAnalysis.CSharp.Syntax;
using Xunit;
using WiseOwl.Cobol.Frontend.Pipeline;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>
/// ⛔ THE VERSIONS A COMPILED MODULE IS REFUSED BY ARE PINNED BESIDE WHAT THEY GUARD (docs/rearchitecture/DESIGN-external-repository.md §15.4, §17.2 "Boundary layout"). Every module records the runtime
/// version and the call ABI it was compiled against, and a run unit refuses a module whose runtime MAJOR or call ABI
/// differs, or whose runtime MINOR is newer than its own (<see cref="RuntimeAbi.Skew"/>). That refusal is only as good as the bumps: a change on either side of the
/// activation boundary that keeps the numbers strands an old module that loads, runs, and reads its arguments wrongly.
/// So each number is pinned beside a hash of what it guards, and the test is red when the hash moves without the number:
/// <list type="bullet">
///   <item><b>The runtime MAJOR</b> (<see cref="RuntimeAbi.Version"/>, the runtime's <c>AssemblyVersion</c> in its project file)
///     beside the shipped public surface, <c>src/WiseOwl.Cobol.Runtime/PublicAPI.Shipped.txt</c>: a new member goes in
///     <c>PublicAPI.Unshipped.txt</c> and raises the minor; a removed or changed member edits the Shipped file, which is
///     an incompatible change and raises the major. The runtime codecs' images of sample values per byte form ride the
///     same pin: a codec that lays out a value differently is an incompatible change too.</item>
///   <item><b>The call ABI</b> (<see cref="RuntimeAbi.CallAbi"/>) beside the boundary-layout fixture: one caller and one
///     callee whose formals cover each byte form, sign arrangement, width class and crossing arm a Format 1 CALL can
///     pass, compiled by THIS compiler; the hash reads the boundary's compiler-side decisions in the emitted code — each
///     argument's <c>CobolArg</c> (the crossing arm, carrier type and description it carries), the callee's formal
///     adapters (<c>ActivationCrossing.Of</c>, <c>FormalCarrierTreeType</c>), the registered formals and RETURNING item
///     (<c>RegisteredFormal</c> / <c>RegisteredReturning</c>) and every profile and group atom array they name.</item>
/// </list>
/// ⛔ The pin is a FILE nobody edits, <c>src/WiseOwl.Cobol.Runtime/RuntimeAbi.pin</c>: this class MEASURES the
/// numbers and the hashes and writes them when <c>WISEOWL_COBOL_WRITE_ABI_PIN=1</c> (as <c>WISEOWL_COBOL_WRITE_DIAGNOSTICS_DOC</c> has its test write the
/// diagnostics doc), driven by <c>scripts/abi_pin.py</c>. When a hash moves: decide whether the boundary really changed. If
/// it did, <c>python scripts/abi_pin.py bump --runtime-major</c> (a surface removal or a codec change), <c>bump --runtime-minor</c> (an added member) or
/// <c>bump --call-abi</c> (a compiler-side crossing change) raises the number in the runtime's project file or
/// <see cref="RuntimeAbi.CallAbi"/> and has this class write the hashes. If the change is a pure rename with no effect on
/// what crosses (a temporary's name), <c>python scripts/abi_pin.py repin</c> alone, and say why in the commit. Two branches
/// that each changed the pin conflict in plain git (kb/Work PB5110, no merge driver): take main's pin, re-apply the branch's own
/// bump and let this class measure the merged tree; this test and the public-API analyzers (RS0016, RS0017) refuse a wrong merge.
/// </summary>
public sealed class RuntimeAbiPinDriftTests
{
    /// <summary>The environment variable that makes the pin facts WRITE the measurement into the pin file instead of
    /// comparing with it (scripts/abi_pin.py sets it).</summary>
    private const string WriteVariable = "WISEOWL_COBOL_WRITE_ABI_PIN";

    private static readonly Lazy<string> RuntimeHash = new(() => Hash(RuntimeHalf()));
    private static readonly Lazy<string> AddedHash = new(() => Hash(
        File.ReadAllLines(TestRepo.Src("WiseOwl.Cobol.Runtime", "PublicAPI.Unshipped.txt")).Select(l => l.TrimEnd())));
    private static readonly Lazy<string> BoundaryHash = new(() => Hash(BoundaryHalf()));

    private static string PinPath => TestRepo.Src("WiseOwl.Cobol.Runtime", "RuntimeAbi.pin");

    private static bool IsValueLine(string line) => line.Length > 0 && line[0] != '#';

    /// <summary>The pin file's value lines (<c>key value</c>), by key.</summary>
    private static Dictionary<string, string> ReadPin() =>
        File.ReadAllLines(PinPath).Where(IsValueLine).Select(l => l.Split(' ', 2)).ToDictionary(p => p[0], p => p[1], StringComparer.Ordinal);

    /// <summary>Writes the measurement into the pin file's value lines (its header and order are the file's own) when
    /// <see cref="WriteVariable"/> is set; true when it did, and the fact then compares nothing.</summary>
    private static bool WriteWhenAsked()
    {
        if (Environment.GetEnvironmentVariable(WriteVariable) != "1")
            return false;
        var values = new Dictionary<string, string>(StringComparer.Ordinal)
        {
            ["runtime-major"] = RuntimeAbi.Version.Major.ToString(CultureInfo.InvariantCulture),
            ["runtime-hash"] = RuntimeHash.Value,
            ["runtime-minor"] = RuntimeAbi.Version.Minor.ToString(CultureInfo.InvariantCulture),
            ["added-hash"] = AddedHash.Value,
            ["call-abi"] = RuntimeAbi.CallAbi.ToString(CultureInfo.InvariantCulture),
            ["boundary-hash"] = BoundaryHash.Value,
        };
        var lines = File.ReadAllLines(PinPath).Select(l => IsValueLine(l) && values.TryGetValue(l.Split(' ')[0], out var v) ? $"{l.Split(' ')[0]} {v}" : l);
        File.WriteAllText(PinPath, string.Join('\n', lines) + "\n");
        return true;
    }

    /// <summary>The boundary-layout fixture: every elementary category and byte form a Format 1 CALL passes BY
    /// REFERENCE and BY CONTENT, a group and a table, and a RETURNING item, with EC-PROGRAM-ARG-MISMATCH checking on
    /// so the callee registers each formal's whole description.</summary>
    private const string Fixture = """
        >>TURN EC-PROGRAM-ARG-MISMATCH CHECKING ON
        IDENTIFICATION DIVISION.
        PROGRAM-ID. ABICALLER.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 W-X   PIC X(5) VALUE "ABCDE".
        01 W-N   PIC N(3) VALUE N"XYZ".
        01 W-D   PIC 9(4) VALUE 1234.
        01 W-DS  PIC S9(4) VALUE -1234.
        01 W-DL  PIC S9(4) SIGN LEADING SEPARATE VALUE -1234.
        01 W-DT  PIC S9(4) SIGN TRAILING SEPARATE VALUE -1234.
        01 W-DO  PIC S9(4) SIGN LEADING VALUE -1234.
        01 W-P   PIC S9(5)V99 PACKED-DECIMAL VALUE -12345.67.
        01 W-B   PIC S9(9) BINARY VALUE -123456789.
        01 W-BU  PIC 9(4) COMP-5 VALUE 4321.
        01 W-BL  BINARY-LONG VALUE -42.
        01 W-BD  BINARY-DOUBLE UNSIGNED VALUE 42.
        01 W-F   FLOAT-LONG VALUE 1.5.
        01 W-FS  FLOAT-SHORT VALUE 2.5.
        01 W-E   PIC Z,ZZ9.99 VALUE 1234.5.
        01 W-AE  PIC XXBXX VALUE "ABCD".
        01 W-BO  PIC 1(4) VALUE B"1010".
        01 W-G.
           05 W-GA PIC X(2) VALUE "GH".
           05 W-GB PIC 9(3) VALUE 7.
        01 W-T.
           05 W-TE PIC 9(2) OCCURS 3 VALUE 5.
        01 W-R   PIC S9(4) VALUE 0.
        PROCEDURE DIVISION.
            CALL "ABICALLEE" USING BY REFERENCE W-X W-N W-D W-DS W-DL W-DT W-DO W-P W-B W-BU W-BL W-BD
                W-F W-FS W-E W-AE W-BO W-G W-T
                RETURNING W-R
            CALL "ABICALLEE" USING BY CONTENT W-X W-N W-D W-DS W-DL W-DT W-DO W-P W-B W-BU W-BL W-BD
                W-F W-FS W-E W-AE W-BO W-G W-T
                RETURNING W-R
            STOP RUN.
        END PROGRAM ABICALLER.
        >>TURN EC-PROGRAM-ARG-MISMATCH CHECKING ON
        IDENTIFICATION DIVISION.
        PROGRAM-ID. ABICALLEE.
        DATA DIVISION.
        LINKAGE SECTION.
        01 L-X   PIC X(5).
        01 L-N   PIC N(3).
        01 L-D   PIC 9(4).
        01 L-DS  PIC S9(4).
        01 L-DL  PIC S9(4) SIGN LEADING SEPARATE.
        01 L-DT  PIC S9(4) SIGN TRAILING SEPARATE.
        01 L-DO  PIC S9(4) SIGN LEADING.
        01 L-P   PIC S9(5)V99 PACKED-DECIMAL.
        01 L-B   PIC S9(9) BINARY.
        01 L-BU  PIC 9(4) COMP-5.
        01 L-BL  BINARY-LONG.
        01 L-BD  BINARY-DOUBLE UNSIGNED.
        01 L-F   FLOAT-LONG.
        01 L-FS  FLOAT-SHORT.
        01 L-E   PIC Z,ZZ9.99.
        01 L-AE  PIC XXBXX.
        01 L-BO  PIC 1(4).
        01 L-G.
           05 L-GA PIC X(2).
           05 L-GB PIC 9(3).
        01 L-T.
           05 L-TE PIC 9(2) OCCURS 3.
        01 L-R   PIC S9(4).
        PROCEDURE DIVISION USING L-X L-N L-D L-DS L-DL L-DT L-DO L-P L-B L-BU L-BL L-BD
            L-F L-FS L-E L-AE L-BO L-G L-T RETURNING L-R.
            MOVE 1 TO L-R
            GOBACK.
        END PROGRAM ABICALLEE.
        """;

    [Fact]
    public void TheRuntimeMajor_IsPinnedBesideTheShippedSurfaceAndTheCodecImages()
    {
        if (WriteWhenAsked())
            return;
        var pin = ReadPin();
        string hash = RuntimeHash.Value;
        Assert.True(RuntimeAbi.Version.Major.ToString(CultureInfo.InvariantCulture) == pin["runtime-major"] && hash == pin["runtime-hash"],
            $"the runtime's major is {RuntimeAbi.Version.Major} (pinned {pin["runtime-major"]}) and its shipped surface and codec "
            + $"images hash to {hash} (pinned {pin["runtime-hash"]}). A removed or changed public member, or a codec that lays "
            + "a value out differently, is an incompatible change: `python scripts/abi_pin.py bump --runtime-major`; a pure "
            + "rename: `python scripts/abi_pin.py repin` (RuntimeAbiPinDriftTests summary; DESIGN-external-repository §15.4).");
    }

    [Fact]
    public void TheRuntimeMinor_IsPinnedBesideTheAddedSurface()
    {
        if (WriteWhenAsked())
            return;
        var pin = ReadPin();
        string hash = AddedHash.Value;
        Assert.True(RuntimeAbi.Version.Minor.ToString(CultureInfo.InvariantCulture) == pin["runtime-minor"] && hash == pin["added-hash"],
            $"the runtime's minor is {RuntimeAbi.Version.Minor} (pinned {pin["runtime-minor"]}) and the members added to its surface "
            + $"(PublicAPI.Unshipped.txt) hash to {hash} (pinned {pin["added-hash"]}). A module that uses an added member fails on a "
            + "runtime without it: `python scripts/abi_pin.py bump --runtime-minor`; a member removed or changed, in either list: "
            + "`bump --runtime-major` (DESIGN-external-repository §15.4).");
    }

    [Fact]
    public void TheCallAbi_IsPinnedBesideTheBoundaryLayout()
    {
        if (WriteWhenAsked())
            return;
        var pin = ReadPin();
        string hash = BoundaryHash.Value;
        Assert.True(RuntimeAbi.CallAbi.ToString(CultureInfo.InvariantCulture) == pin["call-abi"] && hash == pin["boundary-hash"],
            $"the call ABI is {RuntimeAbi.CallAbi} (pinned {pin["call-abi"]}) and the boundary-layout fixture's compiler-side "
            + $"decisions hash to {hash} (pinned {pin["boundary-hash"]}). A changed crossing arm, carrier type, registered "
            + "profile or width makes a new caller and an old callee disagree: `python scripts/abi_pin.py bump --call-abi`; a "
            + "pure rename: `python scripts/abi_pin.py repin` (RuntimeAbiPinDriftTests summary; DESIGN-external-repository §15.4).");
    }

    [Fact]
    public void TheEmittedRecord_StatesTheVersionsThisRuntimeDeclares()
    {
        string cs = EmitFixture();
        Assert.Contains($"({WiseOwl.Cobol.Runtime.Repository.CobolRepositoryAttribute.CurrentSchemaVersion}, \"{RuntimeAbi.Version}\", {RuntimeAbi.CallAbi}, Registrar = \"Cobol.ABIFIXTURE.__CobolModule\"", cs, StringComparison.Ordinal);
        Assert.Contains($"RegisterModule(\"Cobol.ABIFIXTURE.__CobolModule\", \"{RuntimeAbi.Version}\", {RuntimeAbi.CallAbi}, Register, new global::System.Action[] {{  }}, SignEncoding.Ibm)", cs, StringComparison.Ordinal);
        Assert.Contains("SignEncoding = global::WiseOwl.Cobol.Runtime.Values.Numeric.SignEncoding.Ibm", cs, StringComparison.Ordinal);   // the fixture holds a signed DISPLAY item (ModuleRepresentation)
    }

    /// <summary>The runtime half: the shipped public surface, and the codecs' image of sample values for every byte
    /// form, sign arrangement and binary width.</summary>
    private static IEnumerable<string> RuntimeHalf()
    {
        foreach (string line in File.ReadAllLines(TestRepo.Src("WiseOwl.Cobol.Runtime", "PublicAPI.Shipped.txt")))
            yield return line.TrimEnd();
        Int128[] samples = [0, 7, -7, 1234, -1234];
        foreach (var encoding in Enum.GetValues<SignEncoding>())
            foreach (var sign in Enum.GetValues<NumericSign>().Where(s => s != NumericSign.BinaryMinus))
                foreach (var v in samples)
                    yield return Image(new NumProfile { Digits = 4, FractionDigits = 1, Signed = true, SignKind = sign, SignEncoding = encoding,
                        Truncation = NumericTruncation.DigitCount, ByteForm = NumericByteForm.Zoned }, v);
        foreach (var v in samples)
            yield return Image(new NumProfile { Digits = 4, FractionDigits = 0, Signed = false, Truncation = NumericTruncation.DigitCount,
                ByteForm = NumericByteForm.Zoned }, Int128.Abs(v));
        foreach (int width in new[] { 1, 2, 4, 8, 16 })
            foreach (bool signed in new[] { true, false })
                foreach (var v in samples)
                    yield return Image(new NumProfile { Digits = 2 * width, FractionDigits = 0, Signed = signed,
                        SignKind = signed ? NumericSign.BinaryMinus : NumericSign.TrailingOverpunch, Truncation = NumericTruncation.DigitCount,
                        ByteForm = NumericByteForm.Binary, StorageLength = width }, signed ? v : Int128.Abs(v));
        foreach (var form in new[] { NumericByteForm.Packed, NumericByteForm.PackedNoSign })
            foreach (var v in samples)
                yield return Image(new NumProfile { Digits = 5, FractionDigits = 2, Signed = form == NumericByteForm.Packed,
                    Truncation = NumericTruncation.PackedDecimal, ByteForm = form, StorageLength = 3 },
                    form == NumericByteForm.Packed ? v : Int128.Abs(v));
        yield return "X " + Hex(CobolString.Store("ABC", 5));
    }

    private static string Image(NumProfile p, Int128 v) => $"{p} {v} {Hex(NumericImage.FormatImage(v, p))}";

    private static string Hex(string image) => string.Join(" ", image.Select(c => ((int)c).ToString("X4")));

    /// <summary>The compiler half: the boundary decisions in the fixture's emitted C#, read through the Roslyn syntax
    /// tree as tokens (comments and layout are not part of the boundary).</summary>
    private static IEnumerable<string> BoundaryHalf()
    {
        var root = CSharpSyntaxTree.ParseText(EmitFixture()).GetRoot();
        // Each CALL's argument array and RETURNING carrier: the crossing arm, carrier type and description per argument.
        foreach (var call in root.DescendantNodes().OfType<InvocationExpressionSyntax>()
                     .Where(i => i.Expression.ToString() is "RunUnit.Current.Programs.CallProgram" or "RunUnit.Current.Programs.Register"))
            yield return Tokens(call);
        // The callee's formal adapters: how each formal is carried and landed (ActivationCrossing.Of / FormalCarrierTreeType).
        foreach (var method in root.DescendantNodes().OfType<MethodDeclarationSyntax>()
                     .Where(m => m.Identifier.Text == "Call" && m.ParameterList.Parameters.Count == 2))
            yield return Tokens(method);
        // Every numeric profile the two programs declare: the registered and adopted profiles the lines above name.
        foreach (var field in root.DescendantNodes().OfType<FieldDeclarationSyntax>()
                     .Where(f => f.Declaration.Type.ToString() == "NumProfile"))
            yield return Tokens(field);
        // Every §2023:8.5.1.12 atom array the arguments and formal adapters above name by field (GroupAtomTable writes each
        // distinct array once into __GroupAtoms): the shape of a group or table that crosses, which the
        // lines above now carry only as a reference.
        foreach (var field in root.DescendantNodes().OfType<FieldDeclarationSyntax>()
                     .Where(f => f.Declaration.Type.ToString() == "GroupAtom[]"))
            yield return Tokens(field);
    }

    private static string Tokens(SyntaxNode node) => string.Join(" ", node.DescendantTokens().Select(t => t.Text));

    private static string EmitFixture()
    {
        string path = Path.Combine(Path.GetTempPath(), $"abipin_{Guid.NewGuid():N}.cob");
        File.WriteAllText(path, Fixture);
        try
        {
            var diags = new DiagnosticBag();
            var frontend = new FrontendDriver(new FrontendOptions { InitialFormat = TestSourceFormat.Inline, Edition = EditionInfo.Of(2023) });
            var parsed = frontend.Parse(path, diags);
            var tree = parsed.Tree;
            Assert.False(diags.HasErrors, string.Join("\n", diags.Diagnostics));
            var bound = new CompilationGroupBinder().Bind(tree!, new EditionContext(EditionInfo.Of(2023)), parsed.Directives);
            return RoslynBackend.Render(bound, "ABIFIXTURE");
        }
        finally { FileHarness.TryDelete(path); }
    }

    private static string Hash(IEnumerable<string> lines) =>
        Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(string.Join("\n", lines))))[..16];
}
