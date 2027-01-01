// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.CommandLine;
using System.CommandLine.Parsing;
using System.Diagnostics;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Cli;

/// <summary>
/// The <c>cobol</c> command-line driver: a thin shell over <see cref="CompilerDriver"/>, it parses arguments
/// (via <c>System.CommandLine</c>, Microsoft's first-party parser), prints diagnostics, optionally runs the
/// compiled program, and maps the compile outcome to a process exit code. All compilation logic lives in the
/// WiseOwl.Cobol.Compiler library (so it is testable without an exe).
/// </summary>
/// <remarks>
/// Usage: <c>cobol &lt;source.cob&gt;... [-o out.dll] [--main NAME] [--library] [--nist [NAME]] [--std YEAR] [--strict | --permissive] [--compat none|gnucobol]
/// [--copy DIR] [--run] [--sign-encoding ibm|ascii] [--numeric-display decimal|digits] [--source-format fixed|free|auto] [--flag-extensions] [--repository-update on|off]
/// [--repository DIR] [--reference FILE.dll] [--repository-check on|off] [--repository-definitions on|off] [--listing [on|off]] [--listing-output BASE]
/// [--listing-format text|json|html]... [--listing-sections LIST] [--listing-page-length N] [--listing-page-width N]
/// [--backend NAME] [--emit-csharp] [--suppress NAME]... [--warning-as-error NAME]... [--warning-not-as-error NAME]... [--build-report FILE] [--conformance-checking on|off] [--timings]</c>. Every value option accepts both
/// <c>--opt value</c> and <c>--opt=value</c>; no option can swallow a following flag. A compile that prints C# writes it next to the output assembly
/// (<c>&lt;name&gt;.g.cs</c>) so the translation is directly inspectable. The other verbs are <c>check-batch</c>, <c>points-batch</c>, <c>serve</c>, <c>mcs</c>, <c>vscode</c> and
/// <c>--explain</c> (<see cref="Parse"/>).
/// </remarks>
internal static class Program
{
    private static int Main(string[] args)
    {
        // Before anything is written. Diagnostics carry ISO citations (`(ISO §2023:11.10.3 SR5–6)`), and a default
        // Windows console encoding (cp437) does not carry the section sign or the en dash into a redirected capture
        // or a CI log. One rule, one place: WiseOwl.Cobol.Runtime.IO.StandardStreams, which the other process entry,
        // a compiled program's Main (ProgramTable.RunModule), calls too; a host entry never does.
        WiseOwl.Cobol.Runtime.IO.StandardStreams.EnsureUtf8();
        // The command runs on the deep stack, whose first part is committed before the work starts.
        return RunGuarded(args, () => Frontend.Diagnostics.DeepStack.Run(() => Parse(args).Invoke(InvocationWithoutDefaultHandler)), Console.Error);
    }

    /// <summary>System.CommandLine's own handler catches an exception an action throws, prints its text and answers 1, the status of a
    /// generic failure: switched off, the exception reaches <see cref="RunGuarded"/>, the one handler.</summary>
    internal static readonly InvocationConfiguration InvocationWithoutDefaultHandler = new() { EnableDefaultExceptionHandler = false };

    /// <summary>The exit status of a command line the parser refuses (an unknown option, a value an option does not take, no source):
    /// <c>System.CommandLine</c>'s own, after it prints the message and the help text.</summary>
    internal const int UsageErrorExitCode = 1;

    /// <summary>Every exit status the command itself answers with, in order; a <c>--run</c> answers with the program's own. The manual's
    /// exit-status table is held to this list (<c>DocumentedFactsDriftTests</c>).</summary>
    internal static IReadOnlyList<int> ExitStatuses { get; } =
        [.. Enum.GetValues<CompilerDriver.Outcome>().Select(ExitCode)
            .Concat([UsageErrorExitCode, LibraryRunExitCode, DiagnosticHelp.UsageExitCode, InternalErrorExitCode, OutOfMemoryExitCode, DeploymentFaultExitCode,
                McsCommand.NoDirectoryExitCode, McsCommand.StoreRefusedExitCode, McsCommand.InUseExitCode, VsCodeCommand.NotDoneExitCode])
            .Distinct().Order()];

    /// <summary>The exit status of a compiler fault: POSIX sysexits EX_SOFTWARE, the code <see cref="ExitCode"/> gives the backend's
    /// refusal of the C# this compiler generated. Both say the compiler is wrong, never the program: a refusal of the source is 65.</summary>
    internal const int InternalErrorExitCode = 70;

    /// <summary>Where a user reports a problem: the page that offers the repository's issue forms.</summary>
    internal const string ProblemReportUrl = "https://github.com/WiseOwlSoftware/COBOL/issues/new/choose";

    /// <summary>The exit status of a command the host had no memory for: POSIX sysexits EX_OSERR, a fault of the operating system. Nothing
    /// is said of the source: the same command given again, with memory free, answers.</summary>
    internal const int OutOfMemoryExitCode = 71;

    /// <summary>The exit status of a fault in the compiler's own deployment (<see cref="CompilerDeploymentException"/>: its runtime or a
    /// reference assembly missing or not whole): POSIX sysexits EX_OSFILE, a file the program needs is missing or bad. Neither the
    /// compiler's code nor the COBOL source is at fault.</summary>
    internal const int DeploymentFaultExitCode = 72;

    /// <summary>The one last line of defence of every verb: the compile, <c>--run</c>, the listing and both batch verbs
    /// all start from <see cref="Main"/>, and an exception a compiler pass throws would otherwise surface as the runtime's raw unhandled-exception
    /// text, which a user cannot tell from a refusal of the program. This names the fault (the command line, and the pass: the innermost
    /// compiler type on the stack) and prints the whole exception, stack included, so nothing is hidden or swallowed; the status is
    /// <see cref="InternalErrorExitCode"/>. It is not a licence to throw: the fault is a defect of its pass. A run's own exit status passes
    /// through unchanged, and an exception of the compiled program is its own process's, never this one's.
    /// <para>A fault of the compiler's own deployment (<see cref="DeploymentFault"/>) is no defect of a pass: its message alone, which names
    /// the file, says what is wrong with it and what replaces it, is the one line printed, with <see cref="DeploymentFaultExitCode"/>.</para>
    /// <para>Memory the host did not give (<see cref="OutOfMemory"/>) is no defect of a pass either: which pass asked for it is chance. One line says
    /// so, with <see cref="OutOfMemoryExitCode"/>.</para></summary>
    internal static int RunGuarded(IReadOnlyList<string> args, Func<int> invoke, TextWriter error)
    {
        try
        {
            return invoke();
        }
        catch (Exception e) when (DeploymentFault(e) is { } fault)
        {
            error.WriteLine($"cobol: {fault.Message}");
            return DeploymentFaultExitCode;
        }
        catch (Exception e) when (OutOfMemory(e))
        {
            ReportOutOfMemory(e, error);
            return OutOfMemoryExitCode;
        }
        catch (Frontend.Common.UnreadableInputException unreadable)
        {
            error.WriteLine($"error: {unreadable.Message}");
            return ExitCode(CompilerDriver.Outcome.SourceNotFound);
        }
        catch (Exception e)
        {
            error.WriteLine($"internal compiler error: {FaultingPass(e)} threw {e.GetType().Name} while running `cobol {string.Join(' ', args)}`."
                + $" This is a defect in the compiler, not in the COBOL source; please report it, with the source and this text, at {ProblemReportUrl}");
            error.WriteLine(e.ToString());
            return InternalErrorExitCode;
        }
    }

    /// <summary>The deployment fault <paramref name="e"/> is, past the parallel-loop wrapper's <see cref="AggregateException"/> (every
    /// entry of which must be one: a batch with any other fault is an internal error, printed whole); else null.</summary>
    internal static CompilerDeploymentException? DeploymentFault(Exception e) => e switch
    {
        CompilerDeploymentException fault => fault,
        AggregateException { InnerExceptions: [var first, ..] } all when all.InnerExceptions.All(x => DeploymentFault(x) is not null) =>
            DeploymentFault(first),
        _ => null,
    };

    /// <summary>Whether <paramref name="e"/> is memory the host did not give, or was caused by it: the exception itself, one that wraps it (a
    /// type initializer's, a task's), or a system call's error of that kind. Every entry of an <see cref="AggregateException"/> must be one: a
    /// batch with any other fault is an internal error, printed whole.</summary>
    internal static bool OutOfMemory(Exception e) => e switch
    {
        OutOfMemoryException => true,
        AggregateException { InnerExceptions: [_, ..] } all => all.InnerExceptions.All(OutOfMemory),
        { HResult: NotEnoughMemory or OutOfMemoryResult or NoSystemResources or CommitmentLimit } => true,
        { InnerException: { } cause } => OutOfMemory(cause),
        _ => false,
    };

    // The HRESULTs of Windows' ERROR_NOT_ENOUGH_MEMORY, ERROR_OUTOFMEMORY, ERROR_NO_SYSTEM_RESOURCES and ERROR_COMMITMENT_LIMIT, which an
    // IOException, a FileLoadException or a Win32Exception carries.
    private const int NotEnoughMemory = unchecked((int)0x80070008), OutOfMemoryResult = unchecked((int)0x8007000E),
        NoSystemResources = unchecked((int)0x800705AA), CommitmentLimit = unchecked((int)0x800705AF);

    private const string OutOfMemoryText = "cobol: out of memory: the system did not give the compiler the memory it asked for, so the command was not completed."
        + " Nothing is said about the COBOL source: give the command again when more memory is free.";

    /// <summary>Say that the host gave no memory: one line, which holds what the compiler held and where it asked, so that a compiler that asks
    /// for too much can be told from a host that has too little. A host with none left for that detail either gets the constant text.</summary>
    private static void ReportOutOfMemory(Exception e, TextWriter error)
    {
        string text = OutOfMemoryText;
        try
        {
            text += $" (The compiler held {Environment.WorkingSet / (1024 * 1024)} MB, in {FaultingPass(e)}; if the system had memory to spare, please report it, with the source, at {ProblemReportUrl})";
        }
        catch (Exception again) when (OutOfMemory(again)) { }   // the constant text says it
        error.WriteLine(text);
    }

    /// <summary>The compiler type that threw: the innermost stack frame in a <c>WiseOwl.Cobol</c> namespace (past the parallel-loop wrapper's
    /// <see cref="AggregateException"/>), else <c>the compiler</c>: an exception raised outside every
    /// frame of this compiler, whose own stack, printed whole beside this name, says where.</summary>
    private static string FaultingPass(Exception e)
    {
        Exception innermost = e;
        while (innermost is AggregateException { InnerExceptions: [var only] }) innermost = only;
        string? type = new StackTrace(innermost, fNeedFileInfo: false).GetFrames()
            .Select(f => f.GetMethod()?.DeclaringType)
            .FirstOrDefault(t => t?.Namespace is { } ns && ns.StartsWith("WiseOwl.Cobol", StringComparison.Ordinal))?.FullName;
        return type ?? "the compiler";
    }

    /// <summary>The name of the batch-check command, a verb whose first word is not a source file.</summary>
    internal const string CheckBatchName = "check-batch";

    /// <summary>The name of the parse-reading batch command, the other such verb.</summary>
    internal const string PointsBatchName = "points-batch";

    /// <summary>The words that choose another command tree when they stand first (<see cref="Parse"/>).</summary>
    private static readonly string[] Verbs = [CheckBatchName, PointsBatchName, CompileWorker.Name, McsCommand.Name];

    /// <summary>The one route from a command line to its parse. The compile and the other verbs (the batch commands,
    /// <c>serve</c>, <c>mcs</c>, <c>vscode</c>, <c>--explain</c>) are not a command and its children: <c>System.CommandLine</c> writes a parent command's arguments before
    /// a subcommand, both in the subcommand's usage line and in its grammar, so as a subcommand of the compile root
    /// check-batch's help would list <c>&lt;source&gt;</c> and print <c>cobol &lt;source&gt; check-batch
    /// &lt;manifest&gt;</c>, and <c>cobol x.cob check-batch m.tsv</c> would run the batch and ignore <c>x.cob</c>. Each verb
    /// is therefore its own command tree, and the first word chooses the tree.</summary>
    internal static ParseResult Parse(IReadOnlyList<string> args)
    {
        var inputs = new Frontend.Common.CompilationInputs();   // the record of what the command reads, which the compilation goes on with
        return args switch
        {
            [CheckBatchName, ..] => BuildCheckBatchParser().Parse(args),
            [PointsBatchName, ..] => BuildPointsBatchParser().Parse(args),
            [CompileWorker.Name, ..] => CompileWorker.BuildParser().Parse(args),
            [McsCommand.Name, ..] => McsCommand.BuildParser().Parse(args),
            [VsCodeCommand.Name, ..] => VsCodeCommand.BuildParser().Parse(args),
            [DiagnosticHelp.ExplainName, ..] => DiagnosticHelp.BuildParser().Parse(args),
            _ => ResponseFile.Parse(BuildParser(inputs: inputs).Command, args, inputs),
        };
    }

    /// <summary>Whether <paramref name="parse"/> compiles and then runs the program (<c>--run</c>). A parse refused, or one that prints the help or the version, has
    /// another action than the compile's own and does neither, whatever else its words say.</summary>
    internal static bool RunsTheProgram(ParseResult parse) =>
        ReferenceEquals(parse.Action, parse.CommandResult.Command.Action)
        && parse.CommandResult.Command.Options.FirstOrDefault(o => o.Name == RunName) is Option<bool> run && parse.GetValue(run);

    private const string RunName = "--run";

    /// <summary>Build the argument parser (exposed for unit testing the grammar without spawning a process):
    /// the configured <see cref="RootCommand"/> plus a pure resolver that maps a <see cref="ParseResult"/> to the
    /// <see cref="CliOptions"/> DTO (the <c>--nist</c>/<c>--std</c> defaulting is here, testable in isolation).
    /// <paramref name="environment"/> reads an environment variable (the process's when null): the one the parser reads is
    /// <see cref="BackendSelection.EnvironmentVariable"/>, so a test states it instead of setting the process's.</summary>
    /// <param name="environment">The reader of an environment variable; null for the process's.</param>
    /// <param name="inputs">What the command has read, for the compilation it runs; null for a parser that runs none.</param>
    internal static (RootCommand Command, Func<ParseResult, CliOptions> Resolve) BuildParser(Func<string, string?>? environment = null, Frontend.Common.CompilationInputs? inputs = null)
    {
        environment ??= Environment.GetEnvironmentVariable;
        string? backendVariable = environment(BackendSelection.EnvironmentVariable);
        var sourceArgument = new Argument<string[]>("source")
        {
            Description = "The COBOL source file to compile. Several are compiled into one assembly, whose main program is the first "
                + "program of the first source that has one (see --main).",
            Arity = ArgumentArity.OneOrMore,
        };
        // An argument of several values takes every word that is no option, so a misspelled option, or a verb that does not stand first, would be
        // looked for as a file.
        sourceArgument.Validators.Add(result =>
        {
            foreach (var token in result.Tokens)
                if (token.Value.StartsWith('-') && token.Value.Length > 1)
                    result.AddError($"Unrecognized option '{token.Value}' (a source file whose name begins with a hyphen is written ./{token.Value}).");
                else if (Verbs.Contains(token.Value))
                    result.AddError($"'{token.Value}' is a command of its own, not a source file: write it first.");
        });
        var outputOption = new Option<string?>("-o", "--output")
        {
            Description = "Output assembly path (default: the first source's path with a .dll extension).",
            HelpName = "out.dll",
        };
        var mainOption = new Option<string?>("--main")
        {
            Description = "The program the assembly starts, by its PROGRAM-ID (default: the first program of the first source that has one).",
            HelpName = "NAME",
        };
        var libraryOption = new Option<bool>("--library")
        {
            Description = "Make a library: the assembly starts no program, and its programs are called.",
        };
        var buildReportOption = new Option<string?>("--build-report")
        {
            Description = "Write what the compilation read, wrote and found to FILE as JSON, for a build tool.",
            HelpName = "FILE",
        };
        buildReportOption.Validators.Add(result =>
        {
            if (result.GetValueOrDefault<string?>() is { } report && CompilerDriver.Options.PlaceFault("--build-report", report) is { } fault)
                result.AddError($"{fault}.");
        });
        var nistOption = new Option<string?>("--nist")
        {
            Description = "Enable NIST CCVS placeholder preprocessing; the optional test name defaults to the "
                + "source file's base name.",
            Arity = ArgumentArity.ZeroOrOne,   // the name is optional: `--nist` alone is legal
            HelpName = "NAME",
        };
        // A string option whose one validator owns both the accepted spellings and the message, like every
        // sibling value option below. As an Option<int?>, reading a token the parser cannot convert
        // (`--std COBOL-2002`, `--std abc`, `--std ""`) from inside the validator would throw an unhandled
        // InvalidOperationException instead of reporting a usage error.
        var stdOption = new Option<string?>("--std")
        {
            Description = $"Target ISO edition: {string.Join(", ", StdSpellings[..^1])}, or {StdSpellings[^1]} (default: {EditionInfo.Latest.Year}, or {NistEdition} with --nist).",
            HelpName = "YEAR",
        };
        stdOption.Validators.Add(result =>
        {
            if (result.GetValueOrDefault<string?>() is { } v && !TryParseStd(v, out _))
                result.AddError($"--std must be one of {string.Join(", ", StdSpellings)} (got {v}).");
        });
        var permissiveOption = new Option<bool>("--permissive")
        {
            Description = "Accept, with a warning at each use, what the compiler refuses without an option: constructs the edition removed that do something in the program, and "
                + "breaches of a rule that can hide a mistake. Section 3.14 of the conformance statement lists the rules.",
        };
        // The other end of the scale (Acceptance).
        var strictOption = new Option<bool>("--strict")
        {
            Description = "Refuse every nonstandard use: vendor features (section 3.2 of the conformance statement), breaches of a rule that the compiler "
                + "otherwise warns of (section 3.14), and constructs the edition removed.",
        };
        // Whose data the program reads and writes: the mode sets a representation, and accepts what --permissive does.
        var compatOption = ClosedSet<CompatibilityMode>("--compat",
            "Compile a program written for another compiler: none (default) or gnucobol. gnucobol is --permissive, and makes ascii the default "
                + "of --sign-encoding, so that the program reads the data files GnuCOBOL wrote.");
        var copyOption = new Option<string[]>("--copy")
        {
            Description = "A COPY library-text search directory (repeatable), searched in order after the current "
                + "working directory; the source file's own directory is searched only when named here.",
            Arity = ArgumentArity.OneOrMore,
            AllowMultipleArgumentsPerToken = false,   // `--copy A --copy B`, never grabbing the source positional
            HelpName = "DIR",
        };
        var runOption = new Option<bool>(RunName)
        {
            Description = "Run the compiled assembly after a successful compile.",
        };
        // The DISPLAY over-punch convention, Annex A.1 items 177/178.
        // A representation option, orthogonal to --std/--permissive: every edition grants the same latitude
        // (ISO §2023:13.18.52.4 GR4 / GR5 b). An unknown value is refused by the parser exactly as --std's is: a CLI
        // argument error, never a COBOL#### source diagnostic (nothing about the SOURCE is wrong).
        var signEncodingOption = ClosedSet<SignEncoding>("--sign-encoding",
            "DISPLAY operational-sign convention for a signed item whose sign is not SEPARATE: "
                + "ibm ({A-I / }J-R, IBM / Micro Focus compatible) or ascii (plain digits / p-y, as GnuCOBOL stores it). "
                + "The default is ibm, and ascii under --compat gnucobol.");

        // The form DISPLAY gives a numeric operand, Annex A.1 item 56. ISO
        // §2023:14.9.11.4 GR1 leaves the device conversion to the implementor; the default follows GnuCOBOL 3.2.0 (the
        // decimal point, a leading sign) and `digits` keeps the digit image. A representation option, orthogonal to
        // --std/--permissive, refused by the parser when unknown exactly as --sign-encoding's value is.
        var numericDisplayOption = ClosedSet<NumericDisplayForm>("--numeric-display",
            "How DISPLAY shows, and ACCEPT reads, a numeric item: decimal (default — the decimal point and a "
                + "leading +/-, 00012.50 and -00012.50) or digits (the digit image, 0001250 and 000125}, ACCEPT's digit "
                + "window — see --sign-encoding).");

        // The reference format the source starts in. ISO §2023:7.3.24.3 GR2 makes FIXED form the default;
        // free form and the structural auto-detection are the implementor-defined selection mechanism §2023:4.2.10 GR3
        // requires for a nonstandard behavior (docs/conformance DOC-A.1-158). A >>SOURCE FORMAT directive in the
        // text switches the format whichever one it started in. An unknown value is a CLI argument error.
        var sourceFormatOption = ClosedSet<InitialReferenceFormat>("--source-format",
            "Reference format the source starts in, before any >>SOURCE FORMAT directive: fixed "
                + "(default — ISO 7.3.24.3), free, or auto (detect fixed or free form from the text's layout).");

        // The code generator a compilation uses (Backends.Create). Its spellings are BackendNames', the one set a
        // refusal diagnostic and the manual name; an unknown value is a CLI argument error naming every shipped back end.
        var backendOption = new Option<string?>("--backend")
        {
            Description = $"The back end that generates the assembly, one of {string.Join(", ", BackendNames.All)} (default: "
                + $"{BackendNames.Auto}, which is {BackendNames.Of(BackendNames.Default)}; csharp is C# compiled by Roslyn; "
                + $"srm and cecil write CIL directly). Without the option the environment variable {BackendSelection.EnvironmentVariable} selects it. An explicit srm or cecil refuses, "
                + "by name, a program it does not compile (exit "
                + $"{ExitCode(CompilerDriver.Outcome.BackendRefused)}).",
            HelpName = string.Join("|", BackendNames.All),
        };

        // Write the generated C# beside the assembly. The C# back end always writes it, so the option changes nothing there. The srm and cecil back ends print CIL from the emit tree and write no C#, so the option is
        // refused with them.
        var emitCSharpOption = new Option<bool>("--emit-csharp")
        {
            Description = "Write the generated C# beside the assembly as BASE.g.cs. The C# back end always does; srm and cecil write no C#.",
        };

        // The emit tree the C# back end lowered, written beside the assembly as BASE.tree.txt. A debugging
        // aid for the lowering's authors, so it is hidden from the help and the manual; only the C# printer writes it (csharp, and auto through it).
        var emitTreeOption = new Option<bool>("--emit-tree")
        {
            Description = "Write the lowered emit tree (canonical text, under the tree checker's verdict) beside the assembly as BASE.tree.txt; the csharp back end only.",
            Hidden = true,
        };

        // ISO §2023:4.2.10: "An implementation shall provide a warning mechanism that optionally may be
        // invoked by the user at compile time to indicate use of a nonstandard extension in a compilation group."
        // This is that mechanism. It is a pure opt-in: without it a compile prints exactly what it printed before.
        var flagExtensionsOption = new Option<bool>("--flag-extensions")
        {
            Description = "Warn (COBOL2894) at every use of a nonstandard extension this compiler accepts — a "
                + "construct ISO/IEC 1989 does not define (ISO 4.2.10). Wise Owl COBOL's conformance statement, section 3.2, lists them.",
        };

        // ISO §2023:4.2.2's warning mechanism is one "that optionally may be invoked by the user
        // at compile time", and this is the user's choice of which of its warnings to see. A name no diagnostic answers to is a CLI
        // argument error (WarningSuppression.Problem): a misspelling that muted nothing would pass for a warning the compiler kept.
        var suppressOption = WarningNames("--suppress",
            "Do not report a warning (repeatable): NAME is a diagnostic code (COBOL2187), a diagnostic id or a suppress "
                + "key (recognized-not-implemented), as the diagnostics reference lists them. An error is never suppressed.",
            WiseOwl.Cobol.Frontend.Diagnostics.WarningSuppression.Problem);

        // The warnings a user wants refused: the one way of a build that must be clean. The names are --suppress's, and an unknown one is refused
        // as --suppress refuses it. The compiler decides, not the caller, so that a refused compilation writes nothing.
        var warningAsErrorOption = WarningNames("--warning-as-error",
            "Treat a warning as an error (repeatable): NAME is a name --suppress takes, or all for every warning.",
            WiseOwl.Cobol.Frontend.Diagnostics.WarningPromotion.Problem);
        var warningNotAsErrorOption = WarningNames("--warning-not-as-error",
            "Keep a warning a warning whatever --warning-as-error names (repeatable).",
            WiseOwl.Cobol.Frontend.Diagnostics.WarningSuppression.Problem);

        // What the assembly says of itself and carries: a .NET assembly's identity and files, which no COBOL source states.
        var assemblyAttributeOption = Listed("--assembly-attribute", "NAME=VALUE",
            $"State an attribute of the assembly (repeatable). NAME is one of {AssemblyAttributeOption.Spellings}; Version is the assembly's version (default 0.0.0.0).",
            AssemblyAttributeOption.Problem);
        var resourceOption = Listed("--resource", "[NAME=]FILE",
            "Put a file into the assembly as a managed resource (repeatable), under its own name unless NAME gives one.", ResourceOption.Problem);

        var keyFileOption = new Option<string?>("--key-file")
        {
            Description = "Give the assembly the strong name of the key pair in FILE and sign it.",
            HelpName = "FILE",
        };
        var publicSignOption = new Option<bool>("--public-sign")
        {
            Description = "With --key-file, state the public key and write no signature.",
        };
        var delaySignOption = new Option<bool>("--delay-sign")
        {
            Description = "With --key-file, state the public key and leave room for the signature, which another tool writes.",
        };

        // ISO §2023:4.2.2: the warning mechanism "shall provide a suboption for selection or suppression of
        // checking for violations of the set of conformance rules specified in 14.8.2, Parameters and 14.8.3, Returning items, and in
        // 9.3.8.2.3, Conformance between interfaces". This is that suboption:
        // on (the default) reports each violation as the compile-time error it is; off asks none of those rules, and the standard
        // defines no result for a nonconforming activation. An unknown value is a CLI argument error.
        var conformanceCheckingOption = new Option<string?>("--conformance-checking")
        {
            Description = "Whether the compilation checks the conformance rules for parameters, returning items and interfaces "
                + "(ISO 4.2.2; 14.8.2, 14.8.3, 9.3.8.2.3): on (default — a violation is a compile-time error) or off (no such "
                + "check at compile time).",
            HelpName = string.Join("|", OnOffSpellings),
        };
        conformanceCheckingOption.Validators.Add(result => ValidateOnOff(result, "--conformance-checking"));

        // The compile's per-phase wall time and JIT cost, a table on standard error after the compile.
        var timingsOption = new Option<bool>("--timings")
        {
            Description = "Print a per-phase timing table (preprocess, lex/parse, bind, validate, C# emit, Roslyn compile and emit, "
                + "write, listing) and each bind pass's time to standard error after the compile.",
        };

        // ISO §2023:8.13: "The implementor shall provide a mechanism that allows the user to specify whether to
        // update the external repository when a compilation unit is compiled." This is that mechanism:
        // on (the default) writes every published unit's signature into the module, off
        // writes its index and unit identities only. An unknown value is a CLI argument error.
        var repositoryUpdateOption = new Option<string?>("--repository-update")
        {
            Description = "Whether the compilation updates the external repository (ISO 8.13): on (default — the module "
                + "carries every unit's signature, so a later compilation can bind against it) or off (the module runs and "
                + "is found by name, but carries no signatures).",
            HelpName = string.Join("|", OnOffSpellings),
        };
        repositoryUpdateOption.Validators.Add(result => ValidateOnOff(result, "--repository-update"));

        // The external repository the compilation reads (Annex A.1 item 66):
        // a REPOSITORY specifier the compilation group cannot answer is looked for in the --repository directories in the
        // order given (by default the output directory), then in the --reference assemblies in order (ISO §2023:12.3.8.4 GR10c) /
        // GR11 c)). A place that does not exist is REPO-10 (a bind diagnostic, with every other).
        var repositoryOption = new Option<string[]>("--repository")
        {
            Description = "An external repository directory (repeatable), searched in order for a program or function a "
                + "REPOSITORY paragraph names and this compilation group does not define (ISO 8.13, 12.3.8.4); default: the "
                + "output directory.",
            Arity = ArgumentArity.OneOrMore,
            AllowMultipleArgumentsPerToken = false,   // `--repository A --repository B`, never grabbing the source positional
            HelpName = "DIR",
        };
        var referenceOption = new Option<string[]>("--reference")
        {
            Description = "A compiled Wise Owl COBOL assembly (repeatable) searched, in order, after the --repository "
                + "directories.",
            Arity = ArgumentArity.OneOrMore,
            AllowMultipleArgumentsPerToken = false,
            HelpName = "FILE.dll",
        };
        // ISO §2023:8.13: "The implementor shall provide a mechanism that allows the user to specify whether to flag differences
        // in prototypes and definitions in the compilation group from the information in the external repository."
        // (REPO-9.)
        var repositoryCheckOption = new Option<string?>("--repository-check")
        {
            Description = "Whether the compilation flags a program or function whose signature differs from the information "
                + "the external repository holds for it (ISO 8.13): on (default — a warning naming the entry and the first "
                + "difference) or off.",
            HelpName = string.Join("|", OnOffSpellings),
        };
        repositoryCheckOption.Validators.Add(result => ValidateOnOff(result, "--repository-check"));
        // Whether a published class that is not FINAL carries its definition, so that a module compiled later can copy it into a
        // subclass of several superclasses. The
        // definition is the publisher's source text, so it is the publisher's choice, off by default.
        var repositoryDefinitionsOption = new Option<string?>("--repository-definitions")
        {
            Description = "Whether each published class that is not FINAL carries its definition (its source text after COPY and "
                + "REPLACE), so that a later compilation can inherit it beside another imported class: on, or off (default).",
            HelpName = string.Join("|", OnOffSpellings),
        };
        repositoryDefinitionsOption.Validators.Add(result => ValidateOnOff(result, "--repository-definitions"));

        // The source listing. §1985:IV.7.1 requires "an output listing of the source
        // program in reference format" of each compiler, so it is ON by default at --std 85; the later editions leave it to the
        // implementor (§2023:7.3.18.3 GR1), so it is produced there on request. Every value is checked here, an argument error.
        var listingOption = new Option<string?>("--listing")
        {
            Description = $"Produce a source listing (BASE.lst): on (bare --listing) or off. Default: on at --std {ListingDefault(on: true)}, "
                + $"off at {ListingDefault(on: false)}.",
            Arity = ArgumentArity.ZeroOrOne,   // a bare `--listing` is on
            HelpName = string.Join("|", OnOffSpellings),
        };
        listingOption.Validators.Add(result => ValidateOnOff(result, "--listing"));
        var listingOutputOption = new Option<string?>("--listing-output")
        {
            Description = "Where the listing goes: BASE plus each format's extension; - writes the one format requested to standard "
                + "output (default: the output assembly's path without its extension). Implies --listing on.",
            HelpName = "BASE",
        };
        var listingFormatOption = new Option<string[]>("--listing-format")
        {
            Description = $"A listing format to write ({WiseOwl.Cobol.Listing.ListingOutput.Spellings}): text is BASE.lst, json is "
                + "BASE.lst.json (the versioned JSON document, with its published schema), html is BASE.lst.html (the hyperlinked "
                + "page). Repeatable; default text. Implies --listing on.",
            Arity = ArgumentArity.OneOrMore,
            AllowMultipleArgumentsPerToken = false,   // one format per occurrence: `--listing-format json a.cob` keeps the source
            HelpName = WiseOwl.Cobol.Listing.ListingOutput.Spellings,
        };
        listingFormatOption.Validators.Add(result =>
        {
            foreach (string v in result.GetValueOrDefault<string[]>() ?? [])
                if (!WiseOwl.Cobol.Listing.ListingOutput.TryParse(v, out _))
                    result.AddError($"--listing-format must be one of {WiseOwl.Cobol.Listing.ListingOutput.Spellings.Replace('|', ',')} (got {v}).");
        });
        var listingSectionsOption = new Option<string?>("--listing-sections")
        {
            Description = $"The listing's sections, a comma list of {WiseOwl.Cobol.Listing.ListingSections.Spellings} (default "
                + $"{WiseOwl.Cobol.Listing.ListingSections.StandardSpelling}, which is "
                + string.Join(",", WiseOwl.Cobol.Listing.ListingSectionSet.Standard.Each().Select(WiseOwl.Cobol.Listing.ListingSections.Spelling))
                + "). Implies --listing on.",
            HelpName = "LIST",
        };
        listingSectionsOption.Validators.Add(result =>
        {
            if (result.GetValueOrDefault<string?>() is { } list && !WiseOwl.Cobol.Listing.ListingSections.TryParse(list, out _, out string? problem))
                result.AddError($"--listing-sections: {problem}.");
        });
        // The number an option is given; a text that is none and a number the listing cannot use are errors.
        static int? PageNumber(System.CommandLine.Parsing.ArgumentResult result, string option, Func<int, string?> problemOf)
        {
            string text = result.Tokens[0].Value;
            string? problem = int.TryParse(text, out int n) ? problemOf(n) : $"'{text}' is not a whole number, or is too large";
            if (problem is null) return n;
            result.AddError($"{option}: {problem}.");
            return null;
        }
        var listingPageLengthOption = new Option<int?>("--listing-page-length")
        {
            Description = $"Listing lines per page, the heading included; 0 starts a page only where a section, a page-eject line or a program does (default {WiseOwl.Cobol.Listing.ListingRequest.DefaultPageLength}). Implies --listing on.",
            HelpName = "N",
            CustomParser = result => PageNumber(result, "--listing-page-length", WiseOwl.Cobol.Listing.ListingRequest.PageLengthProblem),
        };
        var listingPageWidthOption = new Option<int?>("--listing-page-width")
        {
            Description = $"Listing columns, {WiseOwl.Cobol.Listing.ListingRequest.MinimumPageWidth} to {WiseOwl.Cobol.Listing.ListingRequest.MaximumPageWidth} (default {WiseOwl.Cobol.Listing.ListingRequest.DefaultPageWidth}). Implies --listing on.",
            HelpName = "N",
            CustomParser = result => PageNumber(result, "--listing-page-width", WiseOwl.Cobol.Listing.ListingRequest.PageWidthProblem),
        };

        // The batch check and --explain are separate trees (Parse), so this description is where the compile's help names them.
        var root = new RootCommand("cobol — translate a COBOL source unit to typed-native .NET (by default C# compiled by Roslyn; --backend selects another). "
            + $"`cobol {CheckBatchName} <manifest>` checks many sources without emitting (`cobol {CheckBatchName} --help`). "
            + $"`cobol {DiagnosticHelp.ExplainName} <code>` prints a diagnostic's reference page. "
            + $"`cobol {McsCommand.Name} status` and `cobol {McsCommand.Name} reset` show and empty the message control system (`cobol {McsCommand.Name} --help`).")
        {
            sourceArgument, outputOption, mainOption, libraryOption, nistOption, stdOption, strictOption, permissiveOption, compatOption, copyOption, runOption,
            signEncodingOption, numericDisplayOption, sourceFormatOption, backendOption, emitTreeOption, emitCSharpOption, flagExtensionsOption, suppressOption, warningAsErrorOption, warningNotAsErrorOption,
            assemblyAttributeOption, resourceOption, keyFileOption, publicSignOption, delaySignOption,
            conformanceCheckingOption, timingsOption, buildReportOption, repositoryUpdateOption,
            repositoryOption, referenceOption, repositoryCheckOption, repositoryDefinitionsOption,
            listingOption, listingOutputOption, listingFormatOption, listingSectionsOption, listingPageLengthOption,
            listingPageWidthOption,
        };
        // A rule over several options reads their values, so it waits for a command line whose every option has as many as it takes: one given twice,
        // or without its value, is an error of its own, which the parser reports.
        void TogetherRule(Action<CommandResult> rule) => root.Validators.Add(result =>
        {
            if (result.Children.OfType<OptionResult>().All(o => o.Tokens.Count >= o.Option.Arity.MinimumNumberOfValues && o.Tokens.Count <= o.Option.Arity.MaximumNumberOfValues))
                rule(result);
        });
        TogetherRule(result =>
        {
            if (!result.GetValue(strictOption)) return;
            bool compatible = ClosedSetOption<CompatibilityMode>.TryParse(result.GetValue(compatOption), out var mode) && mode != CompatibilityMode.None;
            if (result.GetValue(permissiveOption) || compatible)
                result.AddError($"--strict refuses what {(compatible ? "--compat" : "--permissive")} accepts: give one of them.");
        });
        TogetherRule(result =>
        {
            if (result.GetValue(libraryOption) && result.GetValue(mainOption) is not null)
                result.AddError("--library makes an assembly that starts no program, and --main names one to start: give one of them.");
        });
        TogetherRule(result =>
        {
            bool @public = result.GetValue(publicSignOption), delayed = result.GetValue(delaySignOption);
            if (@public && delayed) result.AddError("--public-sign and --delay-sign are two ways to sign: give one of them.");
            else if ((@public || delayed) && result.GetValue(keyFileOption) is null)
                result.AddError($"{(@public ? "--public-sign" : "--delay-sign")} needs --key-file, which names the key.");
        });
        // Two options together: a listing written to standard output is written in one format.
        TogetherRule(result =>
        {
            if (result.GetValue(listingFormatOption) is { Length: > 0 } named
                && WiseOwl.Cobol.Listing.ListingRequest.FormatsProblem(result.GetValue(listingOutputOption), ListingFormatsOf(named)) is { } problem)
                result.AddError($"--listing-format: {problem}.");
        });

        TogetherRule(result =>
        {
            // The one judge of the selection: the option when it is given, else the variable. A name that is no back end is an error naming its
            // source, whichever it is: an invalid WISEOWL_COBOL_BACKEND is never a silent default.
            BackendId? chosen = BackendSelection.Resolve(result.GetValue(backendOption), backendVariable, out string? problem);
            if (chosen is null)
            {
                result.AddError(problem!);
                return;
            }
            BackendId selected = chosen.Value;
            if (result.GetValue(emitTreeOption) && selected is not BackendId.CSharp)
                result.AddError($"--emit-tree needs --backend {BackendNames.Of(BackendId.CSharp)} or {BackendNames.Auto}: only the C# back end writes it.");
            if (result.GetValue(emitCSharpOption) && selected is not BackendId.CSharp)
                result.AddError($"--emit-csharp needs --backend {BackendNames.Of(BackendId.CSharp)} or {BackendNames.Auto}: only the C# back end writes it.");
        });

        CliOptions Resolve(ParseResult parse)
        {
            if (parse.GetValue(sourceArgument) is not [var source, .. var further])
                throw new InvalidOperationException("a command line with no source is refused by the parser, never resolved");
            // The NIST test name is OPTIONAL: `--nist` present means NIST mode (GetResult is non-null even with
            // no value); an absent name is derived from the source file's base name (the CCVS convention).
            bool nistEnabled = parse.GetResult(nistOption) is not null;
            string? nistName = nistEnabled
                ? parse.GetValue(nistOption) ?? Path.GetFileNameWithoutExtension(source)
                : null;
            // --std wins when given; else the NIST CCVS corpus is COBOL-85, otherwise the latest edition.
            // The validator above has already refused any other spelling, so a false here can only be the absent option.
            int std = TryParseStd(parse.GetValue(stdOption), out int stdYear) ? stdYear
                : nistEnabled ? NistEdition : EditionInfo.Latest.Year;
            // The composition root's one construction of the edition: validated here, carried as a value from here on.
            // An absent --compat is the mode None.
            _ = ClosedSetOption<CompatibilityMode>.TryParse(parse.GetValue(compatOption), out var compatibility);
            var edition = EditionInfo.Of(std, parse.GetValue(strictOption) ? Acceptance.Strict : parse.GetValue(permissiveOption) ? Acceptance.Permissive : Acceptance.Default,
                compatibility);

            // The validator above has already refused any unparseable value, so a false here can only be the
            // absent option, whose default the driver knows (CompilerDriver.Options.SignEncodingInForce).
            SignEncoding? signEncoding = ClosedSetOption<SignEncoding>.TryParse(parse.GetValue(signEncodingOption), out var writtenEncoding) ? writtenEncoding : null;
            // Likewise: false can only be the absent option, the decimal form, the documented default.
            _ = ClosedSetOption<NumericDisplayForm>.TryParse(parse.GetValue(numericDisplayOption), out var numericDisplay);
            // Likewise: false can only be the absent option, fixed form, the standard default.
            _ = ClosedSetOption<InitialReferenceFormat>.TryParse(parse.GetValue(sourceFormatOption), out var sourceFormat);
            // Likewise: false can only be the absent option, on, the documented default.
            _ = TryParseOnOff(parse.GetValue(repositoryUpdateOption), out bool repositoryUpdate);
            // Likewise: on, the documented default.
            _ = TryParseOnOff(parse.GetValue(repositoryCheckOption), out bool repositoryCheck);
            // Likewise: off is the documented default, and an absent option parses as false.
            bool repositoryDefinitions = TryParseOnOff(parse.GetValue(repositoryDefinitionsOption), out bool definitionsOn) && definitionsOn;
            // Likewise: on, the documented default.
            _ = TryParseOnOff(parse.GetValue(conformanceCheckingOption), out bool conformanceChecking);
            // A selection the validator accepted (the option, else WISEOWL_COBOL_BACKEND, else the default back end): a parse it refused never reaches here.
            BackendId backend = BackendSelection.Resolve(parse.GetValue(backendOption), backendVariable, out string? backendProblem)
                ?? throw new InvalidOperationException($"the parser accepted a back end selection it cannot resolve: {backendProblem}");
            // No --repository is the output directory (null), never an empty search space.
            string[]? repositories = parse.GetValue(repositoryOption) is { Length: > 0 } named ? named : null;

            // The listing: --listing off wins; a bare --listing, --listing on, or any other listing
            // option asks for one; otherwise the edition decides (on at 85, §1985:IV.7.1).
            string? output = parse.GetValue(listingOutputOption);
            int? pageLength = parse.GetValue(listingPageLengthOption), pageWidth = parse.GetValue(listingPageWidthOption);
            bool listingNamed = parse.GetResult(listingOption) is not null;
            string[]? formats = parse.GetValue(listingFormatOption) is { Length: > 0 } namedFormats ? namedFormats : null;
            string? sections = parse.GetValue(listingSectionsOption);
            bool listingOn = listingNamed ? TryParseOnOff(parse.GetValue(listingOption), out bool on) ? on : true
                : output is not null || formats is not null || sections is not null || pageLength is not null || pageWidth is not null
                  || edition.RequiresSourceListing;
            // The validator above has already refused a list it cannot read, so a false here can only be the absent option.
            var sectionSet = sections is not null && WiseOwl.Cobol.Listing.ListingSections.TryParse(sections, out var namedSections, out _)
                ? namedSections : WiseOwl.Cobol.Listing.ListingSectionSet.Standard;
            var listing = listingOn
                ? new WiseOwl.Cobol.Listing.ListingRequest(output,
                    pageLength ?? WiseOwl.Cobol.Listing.ListingRequest.DefaultPageLength,
                    pageWidth ?? WiseOwl.Cobol.Listing.ListingRequest.DefaultPageWidth,
                    formats is null ? WiseOwl.Cobol.Listing.ListingFormats.Text : ListingFormatsOf(formats)) { Sections = sectionSet }
                : null;

            return new CliOptions(
                source, parse.GetValue(outputOption), nistName, edition,
                parse.GetValue(copyOption) ?? [], parse.GetValue(runOption),
                signEncoding, sourceFormat, parse.GetValue(flagExtensionsOption), numericDisplay, repositoryUpdate,
                repositories, parse.GetValue(referenceOption) ?? [], repositoryCheck, listing,
                parse.GetValue(suppressOption) is { Length: > 0 } suppress ? suppress : null, conformanceChecking,
                parse.GetValue(timingsOption), backend, parse.GetValue(emitTreeOption), repositoryDefinitions,
                further.Length > 0 ? further : null, parse.GetValue(mainOption), parse.GetValue(libraryOption),
                parse.GetValue(warningAsErrorOption) is { Length: > 0 } asErrors ? asErrors : null,
                parse.GetValue(warningNotAsErrorOption) is { Length: > 0 } notAsErrors ? notAsErrors : null, parse.GetValue(buildReportOption),
                parse.GetValue(assemblyAttributeOption) is { Length: > 0 } attributes ? attributes : null,
                parse.GetValue(resourceOption) is { Length: > 0 } resources ? resources : null, parse.GetValue(keyFileOption),
                parse.GetValue(publicSignOption) ? StrongNameSigning.Public : parse.GetValue(delaySignOption) ? StrongNameSigning.Delayed : StrongNameSigning.Full);
        }

        // The root's own action: a bare `cobol <source>` compiles.
        root.SetAction(parse => RunCompile(Resolve(parse), inputs));

        return (root, Resolve);
    }

    /// <summary>The batch-check verb's own command tree, <c>cobol check-batch &lt;manifest&gt;</c> (see <see cref="Parse"/>):
    /// a no-emit batch check (what the edition continuity sweep runs) that parses, edition-validates and bind-checks many
    /// (source, edition) entries in one warm process, skipping the Roslyn backend and a <c>dotnet</c>
    /// cold start per file. Its root carries no argument, so the usage line and the
    /// grammar are exactly the subcommand's.</summary>
    internal static RootCommand BuildCheckBatchParser()
    {
        var manifestArgument = new Argument<string>("manifest")
        {
            Description = "A TSV file; each line `source<TAB>std<TAB>nist-name<TAB>permissive(0|1)` is "
                + "parse+bind-checked (no Roslyn emit). Prints `source<TAB>std<TAB>PASS|FAIL` per line.",
        };
        var checkBatch = new Command(CheckBatchName, CheckBatchDescription)
        {
            manifestArgument,
        };
        checkBatch.SetAction(parse => RunCheckBatch(parse.GetValue(manifestArgument)!));
        var root = new RootCommand(CheckBatchDescription);
        root.Subcommands.Add(checkBatch);
        return root;
    }

    internal static RootCommand BuildPointsBatchParser()
    {
        var manifestArgument = new Argument<string>("manifest")
        {
            Description = "A TSV file; each line `source<TAB>std<TAB>source-format` is parsed under that edition and reference format.",
        };
        var framesOption = new Option<string>("--frames")
        {
            Description = "The grammar rules (comma-separated, lower camel case) whose parse nodes are read.",
            Required = true,
            HelpName = "RULES",
        };
        var operandsOption = new Option<string>("--operands")
        {
            Description = "The grammar rules (comma-separated) whose contexts, inside a node, stand as one placeholder token when they hold more than one.",
            Required = true,
            HelpName = "RULES",
        };
        var flatOption = new Option<string>("--flat")
        {
            Description = "The frames (comma-separated) whose nodes keep every token of their operands, none standing for its context.",
            DefaultValueFactory = _ => "",
            HelpName = "RULES",
        };
        var pointsBatch = new Command(PointsBatchName, PointsBatchDescription)
        {
            manifestArgument, framesOption, operandsOption, flatOption,
        };
        pointsBatch.SetAction(parse => RunPointsBatch(parse.GetValue(manifestArgument)!, new ParseNodeReader.Selection(
            SplitRules(parse.GetValue(framesOption)!), SplitRules(parse.GetValue(operandsOption)!), SplitRules(parse.GetValue(flatOption)!))));
        var root = new RootCommand(PointsBatchDescription);
        root.Subcommands.Add(pointsBatch);
        return root;
    }

    private const string PointsBatchDescription =
        "Parse many (source, edition) entries in one process and print, per entry, the token stream of each parse node of the "
        + "named rules as one JSON line (the conformance suite's coverage measure).";

    private static HashSet<string> SplitRules(string list) =>
        [.. list.Split(',', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries)];

    /// <summary>Read the parse of every entry of a TSV manifest in one warm process, in parallel, and print one JSON line per
    /// entry in the manifest's order: <c>{"source", "std", "parsed", "nodes": [{"rule", "line", "tokens": [[text, type], ...]}]}</c>.
    /// An entry whose std or source format is not one the compiler accepts, or whose source is missing, prints
    /// <c>"parsed": false</c> and no nodes, never a default; the exit status is 0 whatever the entries say, the lines being the answer.</summary>
    private static int RunPointsBatch(string manifestPath, ParseNodeReader.Selection selection)
    {
        RunBatch(manifestPath, line => PointsBatchLine(line, selection), line => PointsLine(line.Split('\t'), new(false, [])));
        return 0;
    }

    /// <summary>Answer every line of the manifest of a batch, in parallel, and print the answers in the manifest's order. An entry whose compilation is an internal error
    /// is answered as <paramref name="failed"/> says and ends no other; the errors are reported when all are answered, with the status of one. A
    /// manifest that cannot be read is <see cref="Frontend.Common.UnreadableInputException"/>.</summary>
    private static void RunBatch(string manifestPath, Func<string, string> answer, Func<string, string> failed)
    {
        string[] entries = new Frontend.Common.CompilationInputs().ReadCommandText("the manifest", manifestPath)
            .Split('\n').Select(l => l.TrimEnd('\r')).Where(l => l.Trim().Length > 0).ToArray();
        var lines = new string[entries.Length];
        var errors = new Exception?[entries.Length];
        Parallel.For(0, entries.Length, i =>
        {
            try { lines[i] = answer(entries[i]); }
            catch (Exception e) { (lines[i], errors[i]) = (failed(entries[i]), e); }   // reported below, whatever it is
        });
        Exception[] thrown = [.. errors.OfType<Exception>()];
        // A fault of the compiler's own deployment is no answer about any entry.
        if (thrown.Any(e => DeploymentFault(e) is not null)) throw thrown.First(e => DeploymentFault(e) is not null);
        foreach (string line in lines) Console.Out.WriteLine(line);
        if (thrown.Length > 0) throw new AggregateException(thrown);
    }

    /// <summary>The JSON line of one points-batch manifest entry (see <see cref="RunPointsBatch"/>).</summary>
    internal static string PointsBatchLine(string manifestLine, ParseNodeReader.Selection selection)
    {
        string[] f = manifestLine.Split('\t');
        string source = f[0];
        ParseNodeReader.Reading reading = new(false, []);
        if (TryParseStd(f.Length > 1 ? f[1] : "", out int year) && File.Exists(source)
            && ClosedSetOption<InitialReferenceFormat>.TryParse(f.Length > 2 && f[2].Length > 0 ? f[2] : null, out var format))
        {
            try
            {
                reading = ParseNodeReader.Read(new CompilerDriver.Options(
                    source, EditionInfo.Of(year), CopyPaths: [Path.GetDirectoryName(Path.GetFullPath(source))!],
                    SourceFormat: format), selection);
            }
            catch (Frontend.Common.UnreadableInputException) { }   // a source there is no reading of, as one that is not there
        }
        return PointsLine(f, reading);
    }

    private static string PointsLine(string[] fields, ParseNodeReader.Reading reading) =>
        System.Text.Json.JsonSerializer.Serialize(new
        {
            source = fields[0],
            std = fields.Length > 1 ? fields[1] : "",
            parsed = reading.Parsed,
            nodes = reading.Nodes.Select(n => new
            {
                rule = n.Rule,
                line = n.Line,
                tokens = n.Tokens.Select(t => new[] { t.Text, t.Type }),
            }),
        });

    private const string CheckBatchDescription =
        "Parse + edition-validate + bind-check many (source, edition) entries in one process (no Roslyn emit).";

    /// <summary>Parse + edition-validate + bind-check every entry of a TSV manifest in one warm process, in
    /// parallel. Each entry
    /// uses the no-emit CheckOnly path (no Roslyn backend, no file writes), so many compiles
    /// run as a single parallel in-process pass. Prints one `source&lt;TAB&gt;std&lt;TAB&gt;
    /// PASS|FAIL` line per entry, in the manifest's order, followed by the entry's further fields, and exits 0 whatever the verdicts are: they are the output the caller aggregates
    /// (e.g. scripts/version-continuity-sweep.sh classifies SKIP85 / OK / breaks).</summary>
    private static int RunCheckBatch(string manifestPath)
    {
        RunBatch(manifestPath, CheckBatchVerdict, line => VerdictLine(line.Split('\t'), passed: false));
        return 0;
    }

    /// <summary>The verdict line of one check-batch manifest entry, <c>source TAB std TAB PASS|FAIL</c> and the nist-name and permissive fields the entry has: two
    /// entries that differ are told apart by their lines. An absent std field is
    /// the default edition (<see cref="EditionInfo.Latest"/>); a PRESENT field that is not an edition (<see cref="TryParseStd"/>)
    /// is a FAIL entry that compiles nothing, never silently checked at the default.</summary>
    internal static string CheckBatchVerdict(string manifestLine)
    {
        string[] f = manifestLine.Split('\t');
        string source = f[0];
        int std = EditionInfo.Latest.Year;
        if (f.Length > 1 && f[1].Length > 0 && !TryParseStd(f[1], out std)) return VerdictLine(f, passed: false);
        string? nist = f.Length > 2 && f[2].Length > 0 ? f[2] : null;
        bool permissive = f.Length > 3 && f[3] == "1";
        var r = CompilerDriver.Compile(new CompilerDriver.Options(
            source, EditionInfo.Of(std, permissive), NistTestName: nist, CheckOnly: true), Backends.Create(BackendNames.Default));
        return VerdictLine(f, r.Success);
    }

    private static string VerdictLine(string[] fields, bool passed) => string.Join('\t',
        [fields[0], fields.Length > 1 && fields[1].Length > 0 ? fields[1] : EditionInfo.Latest.Year.ToString(System.Globalization.CultureInfo.InvariantCulture),
            passed ? "PASS" : "FAIL", .. fields.Skip(2)]);

    /// <summary>The spellings <c>--std</c> accepts: the years of <see cref="EditionInfo.All"/>, the one list of the editions this
    /// compiler targets, written as plain decimal years, so <c>COBOL-2002</c>, <c>+85</c> and an empty value are refused. Derived,
    /// never retyped: an edition added to <see cref="EditionInfo.All"/> is accepted here with no second edit.</summary>
    internal static readonly string[] StdSpellings = EditionInfo.All.ToArray()
        .Select(year => year.ToString(System.Globalization.CultureInfo.InvariantCulture)).ToArray();

    /// <summary>The edition of the NIST CCVS corpus, <c>--nist</c>'s default <c>--std</c>: the suite is COBOL-85's.</summary>
    internal const int NistEdition = 85;

    /// <summary>The <c>--std</c> spellings at which the listing is on (or off) by default: <see cref="EditionInfo.RequiresSourceListing"/>
    /// read over <see cref="EditionInfo.All"/>, so the help text cannot drift from the default it describes.</summary>
    private static string ListingDefault(bool on)
    {
        string[] years = StdSpellings.Where(y => EditionInfo.Of(int.Parse(y, System.Globalization.CultureInfo.InvariantCulture))
            .RequiresSourceListing == on).ToArray();
        return years.Length <= 1 ? string.Concat(years) : $"{string.Join(", ", years[..^1])} and {years[^1]}";
    }

    /// <summary>Parse a <c>--std</c> value (or a check-batch manifest's std field) to its edition year; an absent value answers
    /// false.</summary>
    internal static bool TryParseStd(string? value, out int year)
    {
        year = 0;
        return value is not null && Array.IndexOf(StdSpellings, value) >= 0 && int.TryParse(value, out year);
    }

    /// <summary>The spellings an on/off option (<c>--repository-update</c>, <c>--repository-check</c>, <c>--repository-definitions</c>,
    /// <c>--conformance-checking</c>) accepts.</summary>
    internal static readonly string[] OnOffSpellings = ["on", "off"];

    /// <summary>An option whose value is one of a closed set of spellings (<see cref="ClosedSetOption{TEnum}"/>): its help names them, and any
    /// other value is a command-line argument error that lists them.</summary>
    private static Option<string?> ClosedSet<TEnum>(string name, string description) where TEnum : struct, Enum
    {
        var option = new Option<string?>(name) { Description = description, HelpName = string.Join("|", ClosedSetOption<TEnum>.Spellings) };
        option.Validators.Add(result =>
        {
            if (result.GetValueOrDefault<string?>() is { } v && !ClosedSetOption<TEnum>.TryParse(v, out _))
                result.AddError($"{name} must be one of {string.Join(", ", ClosedSetOption<TEnum>.Spellings)} (got {v}).");
        });
        return option;
    }

    /// <summary>A repeatable option whose values name warnings; <paramref name="problem"/> says why a value names none. A misspelling that did nothing
    /// would pass for a warning the compiler treats otherwise, so it is a command-line argument error.</summary>
    private static Option<string[]> WarningNames(string name, string description, Func<string, string?> problem) =>
        Listed(name, "NAME", description, values => values.Select(problem).FirstOrDefault(p => p is not null));

    /// <summary>An option that is given once for each of its values; <paramref name="problem"/> judges them together.</summary>
    private static Option<string[]> Listed(string name, string helpName, string description, Func<IReadOnlyList<string>, string?> problem)
    {
        var option = new Option<string[]>(name)
        {
            Description = description,
            Arity = ArgumentArity.OneOrMore,
            AllowMultipleArgumentsPerToken = false,   // `--suppress A --suppress B`, never grabbing the source positional
            HelpName = helpName,
        };
        option.Validators.Add(result =>
        {
            if (problem(result.GetValueOrDefault<string[]>() ?? []) is { } why) result.AddError($"{name}: {why}.");
        });
        return option;
    }

    /// <summary>Parse an on/off option's value (case-insensitive); an absent value is the default, on, and answers
    /// false.</summary>
    internal static bool TryParseOnOff(string? value, out bool on)
    {
        on = !string.Equals(value, "off", StringComparison.OrdinalIgnoreCase);   // not a COBOL word: a command-line option value
        return value is not null && (!on || string.Equals(value, "on", StringComparison.OrdinalIgnoreCase));   // not a COBOL word: a command-line option value
    }

    /// <summary>The formats <c>--listing-format</c> names; the option's validator has already refused any other spelling.</summary>
    private static WiseOwl.Cobol.Listing.ListingFormats ListingFormatsOf(IEnumerable<string> spellings)
    {
        WiseOwl.Cobol.Listing.ListingFormats formats = 0;
        foreach (string spelling in spellings)
            if (WiseOwl.Cobol.Listing.ListingOutput.TryParse(spelling, out var format)) formats |= format;
        return formats;
    }

    /// <summary>The validator of an on/off option named <paramref name="option"/>: any other value is an argument error.</summary>
    private static void ValidateOnOff(System.CommandLine.Parsing.OptionResult result, string option)
    {
        if (result.GetValueOrDefault<string?>() is { } v && !TryParseOnOff(v, out _))
            result.AddError($"{option} must be one of {string.Join(", ", OnOffSpellings)} (got {v}).");
    }

    /// <summary>The options <see cref="CompilerDriver"/> compiles with for a resolved command line: the one mapping from
    /// <see cref="CliOptions"/> to <see cref="CompilerDriver.Options"/>, so the conformance suite's in-process runner and its
    /// <c>run.py</c> drift test read the options the command line means from here.</summary>
    internal static CompilerDriver.Options ToDriverOptions(CliOptions options) => new(
        options.SourcePath, options.Edition, options.OutputPath, options.NistTestName, options.CopyPaths,
        SignEncoding: options.SignEncoding, SourceFormat: options.SourceFormat,
        FlagExtensions: options.FlagExtensions, NumericDisplay: options.NumericDisplay,
        RepositoryUpdate: options.RepositoryUpdate, RepositoryPaths: options.RepositoryPaths,
        ReferencePaths: options.ReferencePaths, RepositoryCheck: options.RepositoryCheck, Listing: options.Listing,
        Suppress: options.Suppress, ConformanceChecking: options.ConformanceChecking, RepositoryDefinitions: options.RepositoryDefinitions,
        AdditionalSourcePaths: options.AdditionalSourcePaths, MainProgram: options.MainProgram, Library: options.Library,
        AssemblyAttributes: options.AssemblyAttributes, Resources: options.Resources, KeyFile: options.KeyFile, Signing: options.Signing,
        WarningsAsErrors: options.WarningsAsErrors, WarningsNotAsErrors: options.WarningsNotAsErrors, BuildReportPath: options.BuildReportPath);

    /// <summary>What a compile prints, and the exit code it ends with: the one rendering of a <see cref="CompilerDriver.Result"/> as the
    /// command's standard output and error (the lines of the compilation's own DISPLAY directives, ISO §2023:7.3.12.4 GR1, DOC-A.1-53,
    /// each to the stream it names; every warning, indented, on standard error always, success or failure, so migration
    /// users see them without a failing build; on a failure the back end's failure or refusal headline and every error) and its POSIX exit code
    /// (<see cref="ExitCode"/>). The conformance suite's replay renders the in-process compiler's result through this
    /// too, so what <c>run.py</c> reads of a replayed compile is what it reads of the command's.</summary>
    internal static int Report(CompilerDriver.Result result, TextWriter output, TextWriter error)
    {
        foreach (var transfer in result.CompileOutput)
            (transfer.Stream == WiseOwl.Cobol.Frontend.Diagnostics.CompileOutputStream.Error ? error : output)
                .WriteLine(transfer.Text);
        foreach (string w in DiagnosticHelp.Annotate(result.Diagnostics.Warnings()))
            error.WriteLine($"  {w}");
        if (result.Success) return 0;
        if (result.Status == CompilerDriver.Outcome.BackendError)
            error.WriteLine(BackendFailureHeadline(result.GeneratedSourcePath));
        else if (result.Status == CompilerDriver.Outcome.BackendRefused)
            error.WriteLine(BackendRefusalHeadline);
        foreach (string e in DiagnosticHelp.Annotate(result.Diagnostics.Errors()))
            error.WriteLine($"  {e}");
        return ExitCode(result.Status);
    }

    /// <summary>The <c>--timings</c> line that says which back end the compilation used; null
    /// when none ran.</summary>
    internal static string? BackendLine(CompilerDriver.Result result) =>
        result.Backend is { } used ? $"back end: {BackendNames.Of(used)}" : null;

    /// <summary>Compile per the resolved options, print diagnostics, and map the outcome to a POSIX exit code.</summary>
    private static int RunCompile(CliOptions options, Frontend.Common.CompilationInputs? begun)
    {
        var timings = options.Timings ? WiseOwl.Cobol.Frontend.Diagnostics.PhaseTimings.Start() : null;
        var result = CompilerDriver.Compile(ToDriverOptions(options), Backends.Create(options.Backend, options.EmitTree), begun);
        string table = "";
        if (timings is not null)
        {
            timings.Stop();
            table = timings.Render() + (BackendLine(result) is { } line ? line + Environment.NewLine : "");
            Console.Error.Write(table);
        }

        // `--listing-output -`: the one format requested goes to standard output, before the
        // diagnostics; the request admits exactly one format there (ListingRequest.FormatsProblem). It is streamed
        // through Console.Out, the process's one standard output writer, whose encoding StandardStreams.EnsureUtf8 set from Main:
        // UTF-8 when redirected (the bytes the format's file would hold), the console's wide characters otherwise.
        if (options.Listing is { WritesFiles: false } request && result.Listing is { } document)
            WiseOwl.Cobol.Listing.ListingOutput.Write(request.Formats, document, request, Console.Out);

        int exit = Report(result, Console.Out, Console.Error);
        if (options.BuildReportPath is { } reportPath && !result.OutputsRefused)
            try
            {
                BuildReport.Of(result, exit, table).Write(reportPath);
            }
            catch (Exception e) when (e is IOException or UnauthorizedAccessException)
            {
                Console.Error.WriteLine($"  cannot write the build report '{reportPath}': {e.Message}");
                return exit != 0 ? exit : ExitCode(CompilerDriver.Outcome.OutputNotWritable);
            }
        if (exit != 0) return exit;

        if (options.Run && result.Library)
        {
            // A group with no main program is a library: there is nothing to launch.
            Console.Error.WriteLine($"error: --run: {result.OutputDll} is a library (the source has no program to run as "
                + "the main program); a .NET host calls its host entries.");
            return LibraryRunExitCode;
        }
        return options.Run ? Run(result.OutputDll) : 0;
    }

    /// <summary>The line that introduces a backend failure's diagnostics. It names the generated source only when there is a file to open: a
    /// back end that writes no source text, or a compilation that failed before it wrote any (an expansion assembly's, for one), has no path, and a path the user cannot open is
    /// worse than none.</summary>
    internal static string BackendFailureHeadline(string? generatedSourcePath) =>
        generatedSourcePath is { Length: > 0 } && File.Exists(generatedSourcePath)
            ? $"error: backend compilation failed (generated source at {generatedSourcePath}):"
            : "error: backend compilation failed:";

    /// <summary>The line that introduces a back end's refusal of a program it does not compile: the program
    /// is legal and the compiler is not wrong, so the line says neither.</summary>
    internal const string BackendRefusalHeadline = "error: the selected back end does not compile this program:";

    /// <summary>The exit status of <c>--run</c> given for a library: POSIX sysexits EX_USAGE, a usage error. It is one of
    /// <see cref="ExitStatuses"/>, which the manual's exit-status table is held to.</summary>
    internal const int LibraryRunExitCode = 64;

    /// <summary>The process exit code of a compile outcome, POSIX sysexits: 0 success, 66 no input, 73 an output that cannot be
    /// created (a path naming no file in a directory, or a file the host refuses to write), 65 a data/format
    /// error IN THE SOURCE (a parse error or a binding/conformance diagnostic, the program is wrong), 70 an internal
    /// software error (the backend refused the C# this compiler generated, the compiler is wrong), 69 a service that is
    /// unavailable (EX_UNAVAILABLE: the selected back end does not compile a construct the program uses yet;
    /// the program is legal and another back end compiles it). Every outcome
    /// is named and an unnamed one throws, never a silent 70, which would report a wrong program as a compiler failure.</summary>
    internal static int ExitCode(CompilerDriver.Outcome status) => status switch
    {
        CompilerDriver.Outcome.Success => 0,
        CompilerDriver.Outcome.SourceNotFound => 66,
        CompilerDriver.Outcome.OutputNotWritable => 73,
        CompilerDriver.Outcome.FrontendError or CompilerDriver.Outcome.BindError => 65,
        CompilerDriver.Outcome.BackendError => 70,
        CompilerDriver.Outcome.BackendRefused => 69,
        _ => throw new ArgumentOutOfRangeException(nameof(status), status, "an outcome with no exit code"),
    };

    /// <summary>Launch the compiled assembly via the shared <c>dotnet</c> host and forward its exit code.</summary>
    private static int Run(string dllPath)
    {
        var psi = new ProcessStartInfo("dotnet", $"\"{dllPath}\"") { UseShellExecute = false };
        using var proc = Process.Start(psi);
        proc!.WaitForExit();
        return proc.ExitCode;
    }
}
