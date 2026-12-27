// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using System.Reflection.Metadata;
using System.Reflection.PortableExecutable;
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Compiler.Backend;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Diagnostics;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil.Families;

/// <summary>A test that swaps <see cref="Console.Out"/> or <see cref="Console.Error"/> runs alone: both are process-wide.</summary>
[CollectionDefinition(Name, DisableParallelization = true)]
public sealed class CilConsoleCollection
{
    public const string Name = "cil-console";
}

/// <summary>
/// ⛔ A CIL-COMPILED PROGRAM IS ALSO A CALLEE (kb/Work PB6834 P6, the lead's review item 1). The accepted witnesses run
/// only as main programs; here a program the srm or cecil back end compiles is activated from outside its module:
/// <list type="bullet">
/// <item>by a main program the C# back end compiles into the same directory, which CALLs it twice, CANCELs it and CALLs it
/// again. The callee displays an item with VALUE 1, then moves 2 to it. Its data is static (no INITIAL or RECURSIVE clause),
/// so it is in the last-used state on other than the first activation (§2023:8.6.6), and in the initial state the first
/// time it is activated and the first time after a CANCEL referencing it (§2023:14.6.2.3.2; §2023:14.9.5.4 GR3): 001,
/// 002, then 001. GOBACK returns control to the calling statement (§2023:14.9.18.4 GR2);</item>
/// <item>through its host entry's <c>Call()</c> and <c>Cancel()</c>, invoked by reflection, which must behave the same.</item>
/// </list>
/// <para>THE RUNTIME IS THE VERIFIER (ILVerify over the
/// witness images is the next verification step, kb/Work PB6834): every method the program shell emits is EXECUTED by some test, so CoreCLR JIT
/// compiles, and so type-checks, each of them. <see cref="EveryEmittedMethod_IsExecutedBySomeTest"/> holds the list
/// against the image, and a method the shell starts emitting fails it until its executor is named:</para>
/// <list type="bullet">
/// <item>the program class's <c>.ctor</c>, <c>.cctor</c> (the profiles), <c>Call</c>, <c>__Activate</c> and
/// <c>__Dispatch</c>, and the registrar's <c>EnsureRegistered</c>, <c>Register</c> and factory: the CALL from the C# main
/// (the runtime's sibling probe runs <c>EnsureRegistered</c>, the run unit makes the instance through the factory and
/// activates it through <c>ICobolProgram.Call</c>);</item>
/// <item><c>CloseFiles</c>: the CANCEL, whose implicit CLOSE (§2023:14.9.5.4 GR9) the runtime makes through it;</item>
/// <item>the host entry's <c>Call</c> and <c>Cancel</c>: the reflection test;</item>
/// <item><c>Main</c> and the explicit <c>ICobolProgram.Activate</c>: every accepted witness's run as a main program
/// (<see cref="CilEquivalenceTests"/>), whose run unit activates the main program through <c>Activate</c>;</item>
/// <item>the explicit <c>ICobolProgram.get_Edition</c>, emitted only below COBOL-2023: the earlier editions' witnesses' runs,
/// whose activation boundary reads it.</item>
/// </list>
/// <para>No emitted method is left unexecuted.</para>
/// </summary>
[Collection(CilConsoleCollection.Name)]
public sealed class CilCalleeTests
{
    /// <summary>Three activations' displays: first activation, last-used state, initial state after the CANCEL.</summary>
    private const string Expected = "SUB 001\nSUB 002\nSUB 001\n";

    /// <summary>The callee: static data, a DISPLAY and a MOVE, and GOBACK to its caller.</summary>
    private static string Callee(string name) => CilWitnesses.Fixed($"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. {name}.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 N PIC 9(3) VALUE 1.
        PROCEDURE DIVISION.
        MAIN-PARA.
            DISPLAY "SUB " N.
            MOVE 2 TO N.
            GOBACK.
        """);

    /// <summary>A program with an item, so the shell emits every method it can (the profiles' <c>.cctor</c> included), in
    /// the statements every edition lowers: MOVE, DISPLAY and STOP RUN (COBOL-85 has no GOBACK).</summary>
    private static readonly string Shell = CilWitnesses.Fixed("""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. METHODS.
        DATA DIVISION.
        WORKING-STORAGE SECTION.
        01 N PIC 9(3) VALUE 0.
        PROCEDURE DIVISION.
        MAIN-PARA.
            MOVE 1 TO N.
            DISPLAY N.
            STOP RUN.
        """);

    /// <summary>The C# back end's main program: CALL, CALL, CANCEL, CALL.</summary>
    private static string Caller(string callee) => CilWitnesses.Fixed($"""
        IDENTIFICATION DIVISION.
        PROGRAM-ID. MAINCS.
        PROCEDURE DIVISION.
        MAIN-PARA.
            CALL "{callee}".
            CALL "{callee}".
            CANCEL "{callee}".
            CALL "{callee}".
            STOP RUN.
        """);

    public static TheoryData<string> CilBackEnds => [.. CilWitness.Cil.Select(BackendNames.Of)];

    [Theory]
    [MemberData(nameof(CilBackEnds))]
    public void ACSharpMain_CallsCancelsAndCallsACilProgram_InAnotherModule(string backend)
    {
        BackendId id = CilWitness.Cil.Single(b => BackendNames.Of(b) == backend);
        string callee = "SUB" + backend.ToUpperInvariant()[..3];
        string dir = ScratchDirectory.Create($"cil-callee-{backend}-");
        try
        {
            CompileInto(dir, callee, Callee(callee), CilWitness.Create(id));
            string main = CompileInto(dir, "MAINCS", Caller(callee), new RoslynBackend());
            var psi = new ProcessStartInfo("dotnet") { WorkingDirectory = dir };
            psi.ArgumentList.Add(main);
            ProcessObservation run = ProcessObserver.ObserveOrThrow(psi, runDirectory: dir);
            Assert.True(run.ExitCode == 0 && run.Stderr.Length == 0, $"{backend}: exit {run.ExitCode}\n{run.Stderr}");
            Assert.Equal(Expected, run.Stdout.Replace("\r\n", "\n"));
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    [Theory]
    [MemberData(nameof(CilBackEnds))]
    public async Task TheHostEntry_CallAndCancel_ActivateAndCancelTheProgram(string backend)
    {
        BackendId id = CilWitness.Cil.Single(b => BackendNames.Of(b) == backend);
        // A name of its own per back end: the image is loaded into this process, where an assembly name loads once.
        string callee = "HOST" + backend.ToUpperInvariant()[..3];
        string dir = ScratchDirectory.Create($"cil-host-{backend}-");
        try
        {
            string dll = CompileInto(dir, callee, Callee(callee), CilWitness.Create(id));
            Type entry = ScratchDirectory.LoadAssembly(dll).GetTypes()
                .Single(t => t.IsPublic && t.Name == callee && t.GetMethod("Call", Type.EmptyTypes) is not null);
            Action call = entry.GetMethod("Call", Type.EmptyTypes)!.CreateDelegate<Action>();
            Action cancel = entry.GetMethod("Cancel", Type.EmptyTypes)!.CreateDelegate<Action>();
            var output = new StringWriter { NewLine = "\n" };
            TextWriter saved = Console.Out;
            Console.SetOut(output);
            try
            {
                // A flow of its own, so the run unit the entry activates in is this test's alone.
                await Task.Run(() => { call(); call(); cancel(); call(); });
            }
            finally { Console.SetOut(saved); }
            Assert.Equal(Expected, output.ToString().Replace("\r\n", "\n"));
        }
        finally { ScratchDirectory.Remove(dir); }
    }

    /// <summary>Every method of a CIL-compiled program's image, at 2023 and at 85, is one the class doc names an executor
    /// of. The names are <c>Type::Method</c>; the program, registrar and host entry types are matched by their role.</summary>
    [Theory]
    [MemberData(nameof(CilBackEnds))]
    public void EveryEmittedMethod_IsExecutedBySomeTest(string backend)
    {
        BackendId id = CilWitness.Cil.Single(b => BackendNames.Of(b) == backend);
        foreach (int edition in (int[])[2023, 85])
        {
            string dir = ScratchDirectory.Create($"cil-methods-{backend}-");
            try
            {
                string dll = CompileInto(dir, "METHODS", Shell, CilWitness.Create(id), edition);
                using var pe = new PEReader(File.OpenRead(dll));
                MetadataReader md = pe.GetMetadataReader();
                var unexecuted = new List<string>();
                foreach (MethodDefinitionHandle h in md.MethodDefinitions)
                {
                    MethodDefinition method = md.GetMethodDefinition(h);
                    TypeDefinition type = md.GetTypeDefinition(method.GetDeclaringType());
                    string typeName = md.GetString(type.Name), name = md.GetString(method.Name);
                    if (!Executed(typeName, name, edition))
                        unexecuted.Add($"{typeName}::{name}");
                }
                Assert.True(unexecuted.Count == 0,
                    $"{backend} at {edition}: methods the shell emits that no test is named as executing (name the executor in "
                    + $"CilCalleeTests' doc and here):\n  {string.Join("\n  ", unexecuted)}");
            }
            finally { ScratchDirectory.Remove(dir); }
        }
    }

    /// <summary>Whether the class doc names an executor of <paramref name="type"/>::<paramref name="method"/>.</summary>
    private static bool Executed(string type, string method, int edition) => (type, method) switch
    {
        (ModuleNamespace.RegistrarClass, "EnsureRegistered" or "Register") => true,
        // the factory: a lambda of Register the IL emitter hosts as a method of the registrar (IlLambdaHost), which the run unit calls to make the instance
        (ModuleNamespace.RegistrarClass, _) => method.StartsWith("<Register>b__", StringComparison.Ordinal),
        ("Program", "Main") => true,
        ("METHODS", "Call" or "Cancel") => true,                                  // the host entry
        (_, ".ctor" or ".cctor" or "Call" or "__Activate" or "__Dispatch" or "CloseFiles") => true,
        (_, "WiseOwl.Cobol.Runtime.Control.ICobolProgram.Activate") => true,
        (_, "WiseOwl.Cobol.Runtime.Control.ICobolProgram.get_Edition") => edition < 2023,
        _ => false,
    };

    /// <summary>Compile <paramref name="source"/> as <paramref name="name"/>.dll into <paramref name="dir"/>; its path.</summary>
    private static string CompileInto(string dir, string name, string source, CodeGenBackend backend, int edition = 2023)
    {
        string path = Path.Combine(dir, name + ".cob"), dll = Path.Combine(dir, name + ".dll");
        File.WriteAllText(path, source);
        CompilerDriver.Result result = CompilerDriver.Compile(new CompilerDriver.Options(path, EditionInfo.Of(edition), dll,
            SourceFormat: InitialReferenceFormat.Fixed), backend);
        Assert.True(result.Success, $"{name} with {backend.GetType().Name}: {result.Status}: {string.Join(" | ", result.Diagnostics.Errors())}");
        return dll;
    }
}
