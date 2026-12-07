// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Lowering;

using static WiseOwl.Cobol.Lowering.Emit.EmitText;

/// <summary>
/// ⛔ THE ONE RENDERER OF THE FORMAT-1 USE SELECTION TIERS — ISO/IEC 1989:2023 §2023:14.9.49.4 GR3a)/GR5 (the
/// FILE-NAME scope) followed by GR3 b)/GR6 b)–e) (the OPEN-MODE scope, "for any file open in the input mode or
/// in the process of being opened in the input mode" and its three siblings).
/// <para><b>Why it exists.</b> That switch pair was written THREE times — <c>DispatchEmitter.__IoCheck</c>,
/// <c>EcEmitter.__IoCheckEc</c> and <c>ProgramClassEmitter.__RunGlobalUse</c> — differing only in the per-case
/// action text (<c>return X;</c> / <c>__sel = X; break;</c> / <c>X; return true;</c>) and in the precondition
/// carried into the mode tier. Three copies of one rule is this repo's most reproducible defect shape. The
/// callers now hand in their action text; the RULE is written once.</para>
/// <para>⛔ <b>BOTH TIERS ARE EDITION-INVARIANT, and that is a DETERMINATION, not an omission</b> (kb/Work
/// PB344). Annex E.2 item 19 a)/b) records that an unphrased invalid key condition, and a READ exception that
/// is neither an invalid key nor an at end condition, did not reach an open-mode declarative before this
/// edition. It is INFORMATIVE, it speaks of exactly one prior edition (§2023:E.1, "a list of the substantive changes
/// between the previous COBOL standard and this Working Draft International Standard" — the Introduction names
/// that standard as the 2014 one), and its own justification classes the prior state as defective TEXT rather
/// than as a required behaviour: "The previous COBOL Standard was not clear or missing processing of some I-O
/// exceptions. This change clarifies or corrects that processing", each sub-item adding "This appears to be an
/// error in previous standards." A silence is not a prohibition. For the 1985 edition the behaviour is
/// positively fixed the OTHER way by that edition's own validation suite: NIST CCVS <c>SQ122A</c>,
/// <c>SQ136A</c>, <c>SQ137A</c>, <c>SQ138A</c> and <c>SQ148A</c> each require the open-mode declarative to run
/// for a READ that ends '46' or '47' — <c>SQ137A</c> fails with the literal remark "INPUT DECLARATIVE NOT
/// EXECUTED", citing ANSI X3.23-1985 VII-2 1.3.5 / VII-51 4.6.4(5). Gating it therefore had no basis at 1985 or
/// 2002 and was refuted at 1985; the 2023 rule stands at every edition. (Annex E.2 item 22, the INDEXED
/// after-OPEN READ PREVIOUS change, is the opposite case and IS gated —
/// <see cref="DialectBehavior.IndexedReadPreviousAfterOpenAtEnd"/> — because the prior text is held and differs:
/// the ordinary comparison against OPEN's lowest-ordinal position, §2002:14.8.29.3 GR18c.2.)</para>
/// </summary>
internal static class UseTierEmitter
{
    /// <summary>Emit the GR3 a)/GR5 file-name tier and then the GR3 b)/GR6 b)–e) open-mode tier.
    /// <paramref name="action"/> renders the body of one <c>case</c> for declarative <c>i</c> — the ONE thing
    /// the three call sites disagree about. <paramref name="modeTierWhen"/> is the caller's own precondition on
    /// the mode tier (null = unconditional; it is never an EDITION condition — see the type remarks);
    /// <paramref name="modeTierNote"/> is the trailing generated-source comment that explains it.
    /// <paramref name="globalOnly"/> selects only <c>USE … GLOBAL</c>
    /// declaratives (§2023:14.9.49.4 GR4b's outward walk examines the container's GLOBAL ones alone).
    /// <para>Every case invokes its procedure inside the I-O status trace's selection scope, naming the file whose status selected
    /// it (<see cref="RuntimeApi.FileUseSelected"/>, kb/Work PB6883): written here, once, so no selection path can omit it.</para></summary>
    public static void EmitScopeTiers(CodeWriter w, IReadOnlyList<BoundDeclarative> decls,
        Func<int, string> action, string? modeTierWhen = null, string? modeTierNote = null,
        bool globalOnly = false)
    {
        string Selected(int i) => RuntimeApi.FileUseSelected("__f", action(i));
        bool Qualifies(BoundDeclarative d) => !globalOnly || d.Global;
        if (decls.Any(d => Qualifies(d) && d.Files.Count > 0))
            using (w.Block("switch (__f)"))   // file-name scope first (§2023:14.9.49.4 GR3a/GR5)
            {
                for (int i = 0; i < decls.Count; i++)
                    if (Qualifies(decls[i]))
                        foreach (var f in decls[i].Files)
                            // An OBJECT/FACTORY file's key is its per-instance field, not a constant, so its label is a
                            // case guard (a METHOD's USE ON an object file — kb/Work PB1010; C# CS9135 otherwise). A
                            // program file's literal key keeps its constant label.
                            w.Line(f.InstanceKeyField is null
                                ? $"case {FileKeyExpr(f)}: {Selected(i)}"
                                : $"case var _ when __f == {FileKeyExpr(f)}: {Selected(i)}");
            }
        if (!decls.Any(d => Qualifies(d) && d.ModeIndex is not null)) return;
        // A file the container names in a USE statement without GLOBAL is excepted from the container's open-mode procedures
        // for the same condition (§1985:VIII.4.8.4 GR5b, §2023:14.9.49.4 GR6b: "except those files referenced by file-name-1
        // in another USE statement specifying the same condition"), and that non-GLOBAL declarative is not selectable from a
        // contained program (§1985:X.5.5.4 GR1b), so the outward walk finds no declarative of this container for the file.
        // kb/Work PB5821.
        string? excepted = globalOnly
            ? string.Join(" && ", decls.Where(d => !d.Global).SelectMany(d => d.Files)
                .Select(f => $"__f != {FileKeyExpr(f)}").Distinct())
            : null;
        string? when = modeTierWhen is not null && !string.IsNullOrEmpty(excepted) ? $"({modeTierWhen}) && {excepted}"
            : modeTierWhen ?? (string.IsNullOrEmpty(excepted) ? null : excepted);
        // Open-mode scope (GR3 b)/GR6 b)–e)): the mode the file IS open in when it has a declarative (an OPEN refused '41' leaves
        // the file open as it was: §1985:XIII.4.8.4 GR5b/GR5c, §2023:14.9.49.4 GR6c: "open in the output mode"; kb/Work PB5825),
        // else the mode the executing OPEN or CLOSE is scoped to ("in the process of being opened"). The runtime picks the one
        // mode from the set this unit declares (ExceptionSelectionEmitter.OpenModeSelected, the WHEN arms' too), so the switch stays single:
        // where both modes have a procedure the text names no order, and the open mode's runs, as GnuCOBOL's does (kb/Work PB5878).
        int declared = ExceptionSelectionEmitter.DeclaredModes(
            decls.Where(Qualifies).Select(d => d.ModeIndex).OfType<int>());
        string switchHead = $"switch ({ExceptionSelectionEmitter.OpenModeSelected(declared)})";
        if (when is not null)
            switchHead = $"if ({when}) {switchHead}{(modeTierNote is null ? "" : $"   {modeTierNote}")}";
        using (w.Block(switchHead))
        {
            for (int i = 0; i < decls.Count; i++)
                if (Qualifies(decls[i]) && decls[i].ModeIndex is { } m)
                    w.Line($"case {m}: {Selected(i)}");
        }
    }
}
