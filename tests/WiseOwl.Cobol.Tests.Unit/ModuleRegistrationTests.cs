// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit;

/// <summary>The run unit's ONE module-registration set (docs/rearchitecture/DESIGN-external-repository.md
/// §2023:11.2, §17.3 "One registration set"): <see cref="ProgramTable.RegisterModule(string, string, int, Action, Action[])"/> is the only writer of a run unit's
/// programs, each module is registered once however it is reached (the emitted <c>Main</c>, the sibling-module probe, a
/// host), and a module carrying an already-registered outermost name, or compiled against another runtime major or call
/// ABI, registers NOTHING. ISO/IEC 1989:2023 §2023:8.3.2.2 2) (cite.py OK): "Within a run unit, all instances of a given name
/// that is externalized to the operating environment shall identify the same kind of entity or item ... when two or more
/// source elements identify something with the same externalized name, they refer to the same instance." A refusal is
/// §2023:14.9.4.4 GR3b's EC-PROGRAM-NOT-FOUND ("If the program cannot be located", cite.py OK).</summary>
public sealed class ModuleRegistrationTests
{
    private sealed class Stub : ICobolProgram
    {
        public void Call(CobolArg[] args, CobolArg? returning) { }
        public void Activate() { }
        public void CloseFiles() { }
    }

    private static readonly string Current = RuntimeVersionSkew.Current;

    /// <summary>A module registrar body registering one outermost program per name, as the emitted <c>Register()</c>
    /// does; <paramref name="runs"/> counts how often it runs.</summary>
    private static Action Registrar(ProgramTable table, Action? runs, params (string Name, bool Function)[] units) => () =>
    {
        runs?.Invoke();
        foreach (var (name, function) in units)
            table.Register(name, name, null, initial: false, common: false, recursive: false, _ => new Stub(), isFunction: function);
    };

    private static bool Located(ProgramTable table, string name)
    {
        table.Addresses.EntryOf(name, out bool notFound);
        return !notFound;
    }

    [Fact]
    public void AModule_IsRegisteredOnce_HoweverOftenItIsReached()
    {
        var table = new RunUnit().Programs;
        int runs = 0;
        var body = Registrar(table, () => runs++, ("P2097A", false));
        table.RegisterModule("Cobol.A.__CobolModule", Current, RuntimeAbi.CallAbi, body);
        table.RegisterModule("Cobol.A.__CobolModule", Current, RuntimeAbi.CallAbi, body);   // a host after the probe, say
        Assert.Equal(1, runs);
        Assert.True(Located(table, "P2097A"));
    }

    [Fact]
    public void AModuleOfAnotherRuntimeMajor_IsRefused_AndRegistersNothing()
    {
        var table = new RunUnit().Programs;
        int runs = 0;
        var other = RuntimeVersionSkew.OtherMajor;
        var e = Assert.Throws<CobolCallException>(() =>
            table.RegisterModule("Cobol.B.__CobolModule", other, RuntimeAbi.CallAbi, Registrar(table, () => runs++, ("P2097B", false))));
        Assert.Equal("EC-PROGRAM-NOT-FOUND", e.EcName);
        Assert.Contains(other, e.Message, StringComparison.Ordinal);
        Assert.Contains("major", e.Message, StringComparison.Ordinal);
        Assert.Equal(0, runs);
        Assert.False(Located(table, "P2097B"));
    }

    private static void Register(ProgramTable table, string module, SignEncoding? encoding, string program, Action? runs = null, params Action[] references)
    {
        var body = Registrar(table, runs, (program, false));
        if (encoding is { } stated) table.RegisterModule($"Cobol.{module}.__CobolModule", Current, RuntimeAbi.CallAbi, body, references, stated);
        else table.RegisterModule($"Cobol.{module}.__CobolModule", Current, RuntimeAbi.CallAbi, body, references);
    }

    /// <summary>The run unit's one over-punch convention (<see cref="ModuleRepresentation"/>; DESIGN-external-repository §15.4): the first module that
    /// states one fixes it, a module that states none runs with either, and one that states the other is refused before it registers a program.</summary>
    [Theory]
    [InlineData(SignEncoding.Ibm, SignEncoding.Ascii)]
    [InlineData(SignEncoding.Ascii, SignEncoding.Ibm)]
    public void AModuleOfAnotherSignEncoding_IsRefused_AndRegistersNothing(SignEncoding first, SignEncoding second)
    {
        var table = new RunUnit().Programs;
        int runs = 0;
        Register(table, "S0", null, "P9175N");
        Register(table, "S1", first, "P9175A");
        Register(table, "S2", null, "P9175O");
        Register(table, "S3", first, "P9175B");
        var e = Assert.Throws<CobolCallException>(() => Register(table, "S4", second, "P9175X", () => runs++));
        Assert.Equal("EC-PROGRAM-NOT-FOUND", e.EcName);
        Assert.Contains("Cobol.S4.__CobolModule", e.Message, StringComparison.Ordinal);
        Assert.Contains("--sign-encoding ibm", e.Message, StringComparison.Ordinal);
        Assert.Contains("--sign-encoding ascii", e.Message, StringComparison.Ordinal);
        Assert.Equal(0, runs);
        Assert.False(Located(table, "P9175X"));
        foreach (string program in new[] { "P9175N", "P9175A", "P9175O", "P9175B" }) Assert.True(Located(table, program), program);
    }

    /// <summary>The modules one registration reaches are judged together, and a refused registration decides nothing: neither the module, nor the
    /// ones it names, nor the convention they stated stays, so a module of the other convention registers after it.</summary>
    [Fact]
    public void ARefusedRegistration_LeavesTheRunUnitsConventionUndecided()
    {
        var table = new RunUnit().Programs;
        Assert.Throws<CobolCallException>(() => Register(table, "T1", SignEncoding.Ibm, "P9175C", null,
            () => Register(table, "T2", null, "P9175D", null, () => Register(table, "T3", SignEncoding.Ascii, "P9175E"))));
        foreach (string program in new[] { "P9175C", "P9175D", "P9175E" }) Assert.False(Located(table, program), program);
        Register(table, "T3", SignEncoding.Ascii, "P9175E");
        Assert.True(Located(table, "P9175E"));
        Assert.Throws<CobolCallException>(() => Register(table, "T1", SignEncoding.Ibm, "P9175C"));
    }

    /// <summary>A sibling module is registered inside the CALL that probed for it, so its refusal cites the CALL
    /// rule of the CALLing element's edition: §1985:X.5.2.4 GR3 ("cannot be made available for execution at that time") for a
    /// COBOL-85 caller, and never a 2023 clause; the rule that sets EC-PROGRAM-NOT-FOUND for a later one.</summary>
    [Theory]
    [InlineData(true, "(§1985:X.5.2.4 GR3)")]
    [InlineData(false, "(ISO §2023:14.9.4.4 GR3b — EC-PROGRAM-NOT-FOUND)")]
    public void ARegistrationFault_CitesTheCallRuleOfTheCallersEdition(bool callerIsCobol85, string expected)
    {
        var unit = new RunUnit();
        var table = unit.Programs;
        unit.Modules.PushMain("CALLER", recursive: false, new ActivationContext(null, Edition: callerIsCobol85 ? 85 : 2023, 0, false));
        var skewed = Assert.Throws<CobolCallException>(() =>
            table.RegisterModule("Cobol.E.__CobolModule", Current, RuntimeAbi.CallAbi + 1, Registrar(table, null, ("P6712E", false))));
        var failed = Assert.Throws<CobolCallException>(() =>
            table.RegisterModule("Cobol.F.__CobolModule", Current, RuntimeAbi.CallAbi, () => throw new FormatException("bad")));
        foreach (var e in new[] { skewed, failed })
        {
            Assert.EndsWith(expected, e.Message, StringComparison.Ordinal);
            Assert.Equal(callerIsCobol85, !e.Message.Contains("§2023", StringComparison.Ordinal));
        }
        table.RegisterModule("Cobol.G.__CobolModule", Current, RuntimeAbi.CallAbi, Registrar(table, null, ("P6712G", false)));
        var duplicate = Assert.Throws<CobolCallException>(() =>
            table.RegisterModule("Cobol.H.__CobolModule", Current, RuntimeAbi.CallAbi, Registrar(table, null, ("P6712G", false))));
        Assert.EndsWith(callerIsCobol85 ? "(§1985:X.1.3.8.1; §1985:X.5.2.4 GR3)" : "(ISO §2023:8.3.2.2 GRL2.2; §2023:14.9.4.4 GR3b — EC-PROGRAM-NOT-FOUND)",
            duplicate.Message, StringComparison.Ordinal);
    }

    [Fact]
    public void AModuleOfAnotherCallAbi_IsRefused_AndRegistersNothing()
    {
        var table = new RunUnit().Programs;
        var e = Assert.Throws<CobolCallException>(() =>
            table.RegisterModule("Cobol.C.__CobolModule", Current, RuntimeAbi.CallAbi + 1, Registrar(table, null, ("P2097C", false))));
        Assert.Equal("EC-PROGRAM-NOT-FOUND", e.EcName);
        Assert.Contains($"call ABI {RuntimeAbi.CallAbi + 1}", e.Message, StringComparison.Ordinal);
        Assert.False(Located(table, "P2097C"));
    }

    /// <summary>A module whose code names a type of another one is registered once that one, and each module it names in turn, is compiled for this runtime
    /// (docs/rearchitecture/DESIGN-external-repository.md §15.4). The modules may name each other. A referenced module's programs are not registered by the reference.</summary>
    [Fact]
    public void AModulesReferences_AreAskedForTheirVersion_AndNotRegistered()
    {
        var table = new RunUnit().Programs;
        int asked = 0;
        void A() => table.RegisterModule("Cobol.RA.__CobolModule", Current, RuntimeAbi.CallAbi, Registrar(table, null, ("P8493A", false)), [B]);
        void B()
        {
            asked++;
            table.RegisterModule("Cobol.RB.__CobolModule", Current, RuntimeAbi.CallAbi, Registrar(table, null, ("P8493B", false)), [A]);
        }
        A();
        Assert.Equal(1, asked);
        Assert.True(Located(table, "P8493A"));
        Assert.False(Located(table, "P8493B"));
        B();   // the module's own registration, by a CALL say
        Assert.True(Located(table, "P8493B"));
    }

    [Fact]   // A refusal is the same at every attempt, for each module that reaches the refused one: a module accepted on the way to it is not accepted.
    public void AModuleThatReachesARefusedOne_IsRefused_HoweverOftenAndFromWhereverItIsAsked()
    {
        var table = new RunUnit().Programs;
        void Old() => table.RegisterModule("Cobol.RO.__CobolModule", Current, RuntimeAbi.CallAbi - 1, Registrar(table, null, ("P8493O", false)));
        void B() => table.RegisterModule("Cobol.RB.__CobolModule", Current, RuntimeAbi.CallAbi, Registrar(table, null, ("P8493B", false)), [A]);
        void A() => table.RegisterModule("Cobol.RA.__CobolModule", Current, RuntimeAbi.CallAbi, Registrar(table, null, ("P8493A", false)), [B, Old]);
        foreach (Action attempt in new Action[] { A, B, A, B })
        {
            var e = Assert.Throws<CobolCallException>(attempt);
            Assert.Equal("EC-PROGRAM-NOT-FOUND", e.EcName);
            Assert.Contains("Cobol.RO.__CobolModule", e.Message, StringComparison.Ordinal);
            Assert.Contains($"call ABI {RuntimeAbi.CallAbi - 1}", e.Message, StringComparison.Ordinal);
        }
        Assert.False(Located(table, "P8493A"));
        Assert.False(Located(table, "P8493B"));
    }

    [Theory]   // The report of a missing assembly is a module's absence only when it is an assembly the module's own code names (ModuleNotDeployedTests); any other fault of the reference refuses the module.
    [InlineData(true)]
    [InlineData(false)]
    public void AReferenceWhoseModuleCannotBeAsked_RefusesTheModule_AndSaysWhy(bool missing)
    {
        var table = new RunUnit().Programs;
        Action reference = missing ? static () => throw new FileNotFoundException("no such file", "Elsewhere") : static () => throw new MissingMethodException("no such member");
        var e = Assert.Throws<CobolCallException>(() => table.RegisterModule("Cobol.RN.__CobolModule", Current, RuntimeAbi.CallAbi,
            Registrar(table, null, ("P8493N", false)), [reference]));
        Assert.Contains(missing ? "no such file" : "no such member", e.Message, StringComparison.Ordinal);
        Assert.False(Located(table, "P8493N"));
    }

    [Fact]
    public void AModuleOfANewerRuntimeMinor_IsRefused_AndRegistersNothing()
    {
        var table = new RunUnit().Programs;
        var newerMinor = new Version(RuntimeAbi.Version.Major, RuntimeAbi.Version.Minor + 1, 0, 0).ToString();
        var e = Assert.Throws<CobolCallException>(() =>
            table.RegisterModule("Cobol.D.__CobolModule", newerMinor, RuntimeAbi.CallAbi, Registrar(table, null, ("P2097D", false))));
        Assert.Equal("EC-PROGRAM-NOT-FOUND", e.EcName);
        Assert.Contains(newerMinor, e.Message, StringComparison.Ordinal);
        Assert.Contains("older interface", e.Message, StringComparison.Ordinal);
        Assert.False(Located(table, "P2097D"));
    }

    [Theory]
    [InlineData(false)]   // the second module defines the name as a program again
    [InlineData(true)]    // ... or as a function: one externalized name identifies one kind of entity (§2023:8.3.2.2 2)
    public void AModuleCarryingAnAlreadyRegisteredName_IsRefusedWhole_NamingBothModules(bool asFunction)
    {
        var table = new RunUnit().Programs;
        table.RegisterModule("Cobol.FIRST.__CobolModule", Current, RuntimeAbi.CallAbi,
            Registrar(table, null, ("P2097F", false), ("P2097X", false)));
        var e = Assert.Throws<CobolCallException>(() =>
            table.RegisterModule("Cobol.SECOND.__CobolModule", Current, RuntimeAbi.CallAbi,
                Registrar(table, null, ("P2097S", false), ("P2097X", asFunction))));
        Assert.Equal("EC-PROGRAM-NOT-FOUND", e.EcName);
        Assert.Contains("Cobol.FIRST.__CobolModule", e.Message, StringComparison.Ordinal);
        Assert.Contains("Cobol.SECOND.__CobolModule", e.Message, StringComparison.Ordinal);
        Assert.Contains("P2097X", e.Message, StringComparison.Ordinal);
        // Nothing of the refused module is registered: not its own program, and not a second P2097X.
        Assert.False(Located(table, "P2097S"));
        Assert.True(Located(table, "P2097F"));
    }

    /// <summary>An outermost unit's path is rooted at its EXTERNALIZED name, escaped so that an AS
    /// literal holding the separator never meets a containee's path: <c>AS "A/B"</c> and the containee <c>B</c> of an
    /// outermost <c>A</c> are two paths, and both register.</summary>
    [Fact]
    public void ThePath_IsInjective_EvenForAnExternalizedNameHoldingTheSeparator()
    {
        string a = ProgramTable.OutermostPath("P2843A");
        string contained = ProgramTable.ContainedPath(a, "B");
        string slashed = ProgramTable.OutermostPath("P2843A/B");
        Assert.NotEqual(contained, slashed, StringComparer.OrdinalIgnoreCase);
        Assert.NotEqual(ProgramTable.OutermostPath("P2843A\\/B"), slashed, StringComparer.OrdinalIgnoreCase);
        Assert.Equal(ProgramTable.OutermostPath("P2843A"), ProgramTable.OutermostPath("  P2843A "));   // formed first

        var table = new RunUnit().Programs;
        table.RegisterModule("Cobol.PA.__CobolModule", Current, RuntimeAbi.CallAbi, () =>
        {
            table.Register(a, "P2843A", null, initial: false, common: false, recursive: false, _ => new Stub());
            table.Register(contained, "B", a, initial: false, common: false, recursive: false, _ => new Stub());
        });
        table.RegisterModule("Cobol.PZ.__CobolModule", Current, RuntimeAbi.CallAbi, () =>
            table.Register(slashed, "Z", null, initial: false, common: false, recursive: false, _ => new Stub(),
                externalizedName: "P2843A/B"));
        Assert.True(Located(table, "P2843A"));
        Assert.True(Located(table, "P2843A/B"));
    }

    /// <summary>A class's run-unit keys are rooted at its EXTERNALIZED name, in a namespace no program's
    /// path can enter (<c>OutermostPath</c> escapes every <c>/</c>, so none begins with one), and its two halves are two
    /// identities: <c>CLASS-ID. ACCT</c> and <c>CLASS-ID. ACCT AS "LEDGER-ACCT"</c> differ, a class and an outermost
    /// program of one name differ, and a class named <c>A/FACTORY</c> never meets the factory half of class <c>A</c>.</summary>
    [Fact]
    public void AClassPath_IsRootedAtTheExternalizedName_AndNeverMeetsAProgramOrAHalf()
    {
        Assert.Equal(ProgramTable.ClassPath("P2920A"), ProgramTable.ClassPath("  P2920A "));   // formed first
        Assert.NotEqual(ProgramTable.ClassPath("P2920A"), ProgramTable.ClassPath("P2920-LEDGER"));
        Assert.NotEqual(ProgramTable.ClassPath("P2920A"), ProgramTable.OutermostPath("P2920A"));
        Assert.NotEqual(ProgramTable.ClassHalfPath("P2920A", factory: false), ProgramTable.ClassHalfPath("P2920A", factory: true));
        Assert.NotEqual(ProgramTable.ClassHalfPath("P2920A", factory: true), ProgramTable.ClassHalfPath("P2920A/FACTORY", factory: false));
        Assert.NotEqual(ProgramTable.ClassHalfPath("P2920A", factory: true), ProgramTable.ClassPath("P2920A/FACTORY"));
        Assert.False(ProgramTable.OutermostPath("/P2920A").StartsWith('/'));   // the namespace is the one character no program path begins with
    }

    /// <summary>A registrar that repeats a path, inside its module or across modules, is a compiler
    /// defect, refused LOUDLY rather than replacing a node another unit registered. Like every registrar fault it is
    /// §2023:14.9.4.4 GR3b)'s EC-PROGRAM-NOT-FOUND naming the module and the fault (DESIGN-external-repository §11.2):
    /// the module registers nothing.</summary>
    [Fact]
    public void ARepeatedPath_IsRefusedLoudly_NeverReplacingANode()
    {
        var table = new RunUnit().Programs;
        string w = ProgramTable.OutermostPath("P2843W");
        var inModule = Assert.Throws<CobolCallException>(() =>
            table.RegisterModule("Cobol.PW.__CobolModule", Current, RuntimeAbi.CallAbi, () =>
            {
                table.Register(w, "P2843W", null, initial: false, common: false, recursive: false, _ => new Stub());
                table.Register(w, "P2843V", null, initial: false, common: false, recursive: false, _ => new Stub());
            }));
        Assert.Equal("EC-PROGRAM-NOT-FOUND", inModule.EcName);
        Assert.Contains("already registered", inModule.Message, StringComparison.Ordinal);
        Assert.Contains("InvalidOperationException", inModule.Message, StringComparison.Ordinal);
        Assert.False(Located(table, "P2843W"));   // the module's first unit was staged, not registered

        table.RegisterModule("Cobol.PW2.__CobolModule", Current, RuntimeAbi.CallAbi, () =>
            table.Register(w, "P2843W", null, initial: false, common: false, recursive: false, _ => new Stub()));
        // A hand-made registrar that roots its program at the declared name P2843W while externalizing P2843X.
        var across = Assert.Throws<CobolCallException>(() =>
            table.RegisterModule("Cobol.PX.__CobolModule", Current, RuntimeAbi.CallAbi, () =>
                table.Register(w, "P2843W", null, initial: false, common: false, recursive: false, _ => new Stub(),
                    externalizedName: "P2843X")));
        Assert.Equal("EC-PROGRAM-NOT-FOUND", across.EcName);
        Assert.Contains("Cobol.PW2.__CobolModule", across.Message, StringComparison.Ordinal);
        Assert.False(Located(table, "P2843X"));
    }

    /// <summary>DESIGN-external-repository §11.2: EVERY registrar fault is the CALL's own condition,
    /// EC-PROGRAM-NOT-FOUND with the fault named (a registrar that throws for any reason, the
    /// containee-before-container guard, a static reset that throws as its unit is adopted), and the module registers
    /// NOTHING: not the units its registrar staged before the fault, and not the module itself, so the same module may be
    /// registered again once the cause is gone.</summary>
    [Fact]
    public void ARegistrarFault_IsEcProgramNotFound_AndRegistersNothing()
    {
        var table = new RunUnit().Programs;
        var bodyFault = Assert.Throws<CobolCallException>(() =>
            table.RegisterModule("Cobol.F1.__CobolModule", Current, RuntimeAbi.CallAbi, () =>
            {
                table.Register("P5398A", "P5398A", null, initial: false, common: false, recursive: false, _ => new Stub());
                throw new InvalidOperationException("the registrar's own fault");
            }));
        Assert.Equal("EC-PROGRAM-NOT-FOUND", bodyFault.EcName);
        Assert.Contains("Cobol.F1.__CobolModule", bodyFault.Message, StringComparison.Ordinal);
        Assert.Contains("the registrar's own fault", bodyFault.Message, StringComparison.Ordinal);
        Assert.False(Located(table, "P5398A"));

        var containee = Assert.Throws<CobolCallException>(() =>
            table.RegisterModule("Cobol.F2.__CobolModule", Current, RuntimeAbi.CallAbi, () =>
                table.Register("P5398B/INNER", "INNER", "P5398B", initial: false, common: false, recursive: false, _ => new Stub())));
        Assert.Contains("registered before its container", containee.Message, StringComparison.Ordinal);

        // A static storage object whose creation throws, between two registrations as the registrar emits it: the program registered
        // BEFORE it in the same module is not left behind, and the module is not in the registration set.
        int attempts = 0;
        Action body = () =>
        {
            table.Register("P5398C", "P5398C", null, initial: false, common: false, recursive: false, _ => new Stub());
            if (attempts++ == 0) throw new InvalidOperationException("the static storage fails");
            table.Register("P5398D", "P5398D", null, initial: false, common: false, recursive: true, _ => new Stub(), staticReset: () => { });
        };
        var storage = Assert.Throws<CobolCallException>(() => table.RegisterModule("Cobol.F3.__CobolModule", Current, RuntimeAbi.CallAbi, body));
        Assert.Contains("the static storage fails", storage.Message, StringComparison.Ordinal);
        Assert.False(Located(table, "P5398C"));
        Assert.False(Located(table, "P5398D"));
        table.RegisterModule("Cobol.F3.__CobolModule", Current, RuntimeAbi.CallAbi, body);   // not remembered as registered
        Assert.True(Located(table, "P5398C"));
        Assert.True(Located(table, "P5398D"));
    }

    /// <summary>One module naming one externalized name twice is a registrar defect too (§2023:8.3.2.2 2): refused whole, so the
    /// per-kind name dictionary never sees a duplicate.</summary>
    [Fact]
    public void AModuleCarryingOneOutermostNameTwice_RegistersNothing()
    {
        var table = new RunUnit().Programs;
        var twice = Assert.Throws<CobolCallException>(() =>
            table.RegisterModule("Cobol.T.__CobolModule", Current, RuntimeAbi.CallAbi, () =>
            {
                table.Register("P5398T", "P5398T", null, initial: false, common: false, recursive: false, _ => new Stub());
                table.Register("P5398T-2", "P5398T-2", null, initial: false, common: false, recursive: false, _ => new Stub(),
                    externalizedName: "p5398t");
            }));
        Assert.Contains("twice", twice.Message, StringComparison.Ordinal);
        Assert.False(Located(table, "P5398T"));
    }

    [Fact]
    public void AProgram_IsRegisteredOnlyThroughItsModule()
    {
        var table = new RunUnit().Programs;
        var e = Assert.Throws<InvalidOperationException>(() =>
            table.Register("P2097R", "P2097R", null, initial: false, common: false, recursive: false, _ => new Stub()));
        Assert.Contains("RegisterModule", e.Message, StringComparison.Ordinal);
    }

    [Fact]
    public void TheVersionSkewRule_IsTheMajorTheNewerMinorAndTheCallAbi()
    {
        Assert.Null(RuntimeAbi.Skew(Current, RuntimeAbi.CallAbi));
        // A different major is refused in EITHER direction, and refused as a major (not as an unparsable text).
        Assert.Contains("different major", RuntimeAbi.Skew($"{RuntimeAbi.Version.Major + 1}.0.0.0", RuntimeAbi.CallAbi));
        Assert.Contains("different major", RuntimeAbi.Skew($"{RuntimeAbi.Version.Major - 1}.0.0.0", RuntimeAbi.CallAbi));
        Assert.Contains("different major", RuntimeAbi.Skew(RuntimeVersionSkew.OtherMajor, RuntimeAbi.CallAbi));
        // A newer minor may use a member this runtime lacks; an older one, and another build, use none.
        var v = RuntimeAbi.Version;
        Assert.Contains("older interface", RuntimeAbi.Skew($"{v.Major}.{v.Minor + 1}.0.0", RuntimeAbi.CallAbi));
        for (int older = 0; older < v.Minor; older++)
            Assert.Null(RuntimeAbi.Skew($"{v.Major}.{older}.0.0", RuntimeAbi.CallAbi));
        Assert.Null(RuntimeAbi.Skew($"{v.Major}.{v.Minor}.7.1", RuntimeAbi.CallAbi));
        Assert.NotNull(RuntimeAbi.Skew(Current, RuntimeAbi.CallAbi + 1));
        Assert.NotNull(RuntimeAbi.Skew("not a version", RuntimeAbi.CallAbi));
    }

    /// <summary>The skew witnesses' version of another major (<see cref="RuntimeVersionSkew.OtherMajorOf"/>) is a
    /// different major of the same text length for every major shape, including the all-nines majors where the next
    /// major gains a digit: the conformance witness patches it over the text a compiled module recorded.</summary>
    [Theory]
    [InlineData("0.0.0.0", "1.0.0.0")]
    [InlineData("8.0.0.0", "9.0.0.0")]
    [InlineData("9.0.0.0", "8.0.0.0")]
    [InlineData("10.0.0.0", "11.0.0.0")]
    [InlineData("99.1.2.3", "98.1.2.3")]
    [InlineData("100.0.0.0", "101.0.0.0")]
    public void TheSkewWitnessesOtherMajor_KeepsTheTextLength(string recorded, string expected)
    {
        string other = RuntimeVersionSkew.OtherMajorOf(recorded);
        Assert.Equal(expected, other);
        Assert.Equal(recorded.Length, other.Length);
        Assert.NotEqual(Version.Parse(recorded).Major, Version.Parse(other).Major);
    }
}
