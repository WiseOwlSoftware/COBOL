// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Diagnostics;
using System.Diagnostics.CodeAnalysis;
using System.Globalization;
using System.Reflection;
using WiseOwl.Cobol.Runtime.Repository;

namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// ⛔ WHERE IN THE COBOL SOURCE A RUN UNIT ENDED ABNORMALLY (kb/Work PB9226; ISO §2023:14.6.12): the statement at fault, its
/// source file, line and column, and the program, function or method that holds it, then the statement that activated each
/// source element above it. <see cref="ProgramTable"/>'s abnormal-termination report ends with it.
/// <para><b>Read at termination and nowhere else.</b> A .NET exception carries the stack it was thrown from, and every back end
/// writes a portable PDB beside the assembly with one sequence point for each COBOL statement at the place it is written, a copybook's
/// statements in the copybook (DESIGN-listing.md section 6.9). A run that does not end abnormally pays nothing for this.</para>
/// <para><b>Never a second error.</b> Without a PDB, or when anything fails while the stack is read, there is no place to name, and the
/// report is the condition's alone.</para>
/// </summary>
internal static class TerminationPlace
{
    /// <summary>The most activating statements that are listed: enough for a real chain of calls, and a bound for a recursion.</summary>
    internal const int MostActivators = 20;

    /// <summary>The tag of a method body's C# name, <c>__SUPER_&lt;n&gt;_&lt;class&gt;_&lt;method&gt;</c>, n being the length of the class word
    /// (<c>NamingConvention.SuperTargetName</c>, part of the contract between modules: DESIGN-external-repository §6.2).</summary>
    private const string MethodBodyPrefix = "__SUPER_";

    /// <summary>The names of the C# methods that hold a source element's statements, a program's or function's and a method's
    /// (<c>DispatchEmitter</c>).</summary>
    private const string Dispatcher = "__Dispatch", MethodDispatcher = "__MDispatch";

    /// <summary>One activation on the stack: the source element, and its running statement (null when no PDB gives it).</summary>
    /// <param name="Element">The source element.</param>
    /// <param name="Statement">The place of the statement.</param>
    /// <param name="Encloses">The statement is a PERFORM, or another that executes procedures, and the one at work inside its range is not known.</param>
    private readonly record struct Activation(string Element, string? Statement, bool Encloses);

    /// <summary>The lines that name the place where <paramref name="ending"/> was raised, each preceded by a line end; empty when the place is not
    /// known.</summary>
    /// <param name="ending">The exception that ended the run unit.</param>
    /// <param name="units">The run unit's registered programs and functions.</param>
    [SuppressMessage("Design", "CA1031:Do not catch general exception types",
        Justification = "The place is an addition to the report of a run unit that is ending: whatever keeps it from being read, the report is made without it.")]
    public static string Of(Exception ending, IEnumerable<ProgramNode> units)
    {
        try
        {
            var activations = ActivationsOf(new StackTrace(ending, fNeedFileInfo: true), units);
            if (!activations.Exists(static a => a.Statement is not null)) return "";
            var text = new System.Text.StringBuilder();
            for (int i = 0; i < activations.Count && i <= MostActivators; i++)
            {
                var (element, statement, encloses) = activations[i];
                string relation = i > 0 ? "called from" : statement is null || encloses ? "in" : "at";
                text.Append(Environment.NewLine).Append("   ").Append(relation).Append(' ').Append(
                    statement is null ? element : encloses ? $"{element}, in a procedure executed by {statement}" : $"{statement} in {element}");
            }
            if (activations.Count - 1 > MostActivators) text.Append(Environment.NewLine).Append("   and others");
            return text.ToString();
        }
        catch (Exception) { return ""; }
    }

    /// <summary>The activations of <paramref name="stack"/>, the innermost first. A source element's activation is a run of frames: a PERFORM of a
    /// procedure runs the element's dispatcher again, and the innermost frame is the statement at work. The run ends where another source
    /// element's begins, at the runtime's activation of a program or function, and at the C# method that is a COBOL method's body. At most one more than
    /// the report lists is read: a recursion that used the whole stack has hundreds of thousands.
    /// <para>The CLR's compiler does not record the place of every instruction of optimized code. A dispatcher's frame without a statement is such a one: its place is not
    /// known, and the report says of the frame above it no more than that it executes the procedure.</para></summary>
    private static List<Activation> ActivationsOf(StackTrace stack, IEnumerable<ProgramNode> units)
    {
        var programs = new Dictionary<Type, ProgramNode>();
        foreach (var unit in units)
            if (unit.InstanceType is { } type) programs[type] = unit;
        var activations = new List<Activation>();
        Activation? running = null;
        bool unplaced = false;
        for (int i = 0; i < stack.FrameCount && activations.Count <= MostActivators + 1; i++)
        {
            if (stack.GetFrame(i) is not { } frame) continue;
            if (MethodOf(frame) is not { DeclaringType: { } type } method) continue;
            if (type == typeof(ProgramTable))
            {
                if (method.Name is ProgramTable.ActivationBoundary or ProgramTable.MainActivationBoundary) End();
                continue;
            }
            string? statement = StatementOf(frame);
            if (ElementOf(type, method, written: statement is not null, programs, out bool ends) is not { } element) continue;
            if (running is { } r && r.Element != element) End();
            if (running?.Statement is null)
            {
                running = new Activation(element, statement, Encloses: unplaced);
                unplaced |= statement is null && IsDispatcher(method.Name);
            }
            if (ends) End();
        }
        End();
        return activations;

        void End()
        {
            if (running is { } r) activations.Add(r);
            running = null;
            unplaced = false;
        }
    }

    /// <summary>Whether <paramref name="member"/> is a method that holds a source element's statements; a method's is a local function, <c>&lt;OUTER&gt;g____MDispatch|0_0</c>.</summary>
    private static bool IsDispatcher(string member) =>
        member == Dispatcher || member.Contains($">g__{MethodDispatcher}|", StringComparison.Ordinal);

    /// <summary>The place of the COBOL statement <paramref name="frame"/> runs, as the compiler's messages write one, or null.</summary>
    private static string? StatementOf(StackFrame frame) =>
        frame.GetFileName() is { } file && frame.GetFileLineNumber() is var line and > 0
            ? string.Create(CultureInfo.InvariantCulture, $"{file}({line},{frame.GetFileColumnNumber()})")
            : null;

    [UnconditionalSuppressMessage("Trimming", "IL2026", Justification = "A trimmed application whose method metadata is gone has no place to name, and the report is made without one.")]
    private static MethodBase? MethodOf(StackFrame frame) => frame.GetMethod();

    /// <summary>The COBOL source element whose statements <paramref name="method"/> of <paramref name="type"/> runs, as the report names it, or null
    /// when it is no source element's code: a method of the runtime or of the host, or the member that only passes an INVOKE to a method's body.</summary>
    /// <param name="type">The type that declares the method.</param>
    /// <param name="method">The method.</param>
    /// <param name="written">Whether the frame is at a COBOL statement.</param>
    /// <param name="programs">The programs and functions of the run unit by their generated class.</param>
    /// <param name="ends">Whether the frame is a COBOL method's whole activation: the frame above it is the activator's.</param>
    private static string? ElementOf(Type type, MethodBase method, bool written, Dictionary<Type, ProgramNode> programs, out bool ends)
    {
        ends = false;
        string name = method.Name;
        // A lambda or local function, <OUTER>g__NAME|0_0, runs for the method it is written in; C# may put it in a class of its own.
        bool nested = name.StartsWith('<') && name.IndexOf('>') > 1;
        if (nested) name = name[1..name.IndexOf('>')];
        Type? outer = type;
        for (; outer is not null; outer = outer.DeclaringType)
        {
            if (programs.TryGetValue(outer, out var unit)) return $"{(unit.IsFunction ? "function" : "program")} {unit.Name}";
            if (typeof(CobolObject).IsAssignableFrom(outer)) break;
        }
        if (outer is null || outer.Assembly == typeof(TerminationPlace).Assembly) return null;
        string? classWord = null;
        if (name.StartsWith(MethodBodyPrefix, StringComparison.Ordinal)
            && name.IndexOf('_', MethodBodyPrefix.Length) is var digits and > 0
            && int.TryParse(name.AsSpan(MethodBodyPrefix.Length, digits - MethodBodyPrefix.Length), NumberStyles.None, CultureInfo.InvariantCulture, out int length))
        {
            classWord = name.Substring(digits + 1, length);
            name = name[(digits + length + 2)..];
        }
        else if (!written) return null;
        ends = !nested;
        string className = CobolObject.ClassWordOf(outer) ?? classWord ?? outer.Name;
        return MethodWord(outer, name) is { } word ? $"{word} of class {className}" : $"class {className}";
    }

    /// <summary>The COBOL method whose C# member in <paramref name="type"/> is <paramref name="member"/>, or null for one whose module records no
    /// methods.</summary>
    [UnconditionalSuppressMessage("Trimming", "IL2070", Justification = "A member the trimmer removed is not found, and the report names the class alone.")]
    private static string? MethodWord(Type type, string member)
    {
        foreach (var candidate in type.GetMethods(BindingFlags.Public | BindingFlags.NonPublic | BindingFlags.Instance | BindingFlags.Static | BindingFlags.DeclaredOnly))
            if (candidate.Name == member && candidate.GetCustomAttribute<CobolMethodAttribute>() is { } declared)
                return declared.PropertyName is { } property
                    ? $"the {(declared.Accessor == RepositoryAccessor.Get ? "GET" : "SET")} method of property {property}"
                    : $"method {declared.Name}";
        return null;
    }
}
