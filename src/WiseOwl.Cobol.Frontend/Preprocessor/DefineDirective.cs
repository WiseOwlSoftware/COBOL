// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Expressions;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>What one applied-or-refused <c>&gt;&gt;DEFINE</c> did to <paramref name="Name"/>: wrote it
/// (<paramref name="Written"/> is the operand as written) or REFUSED it (<paramref name="Refused"/>; reported at the
/// directive, table unchanged).</summary>
internal readonly record struct DefineEffect(string Name, string Written, bool Refused = false)
{
    public static DefineEffect RefusalOf(string name) => new(name, "", Refused: true);
}

/// <summary>
/// The <c>&gt;&gt;DEFINE</c> directive (ISO §2023:7.3.11): its general format, the rules of the compilation-variable-name it
/// writes, and its effect on the <see cref="CompilationVariableTable"/>.
/// </summary>
internal sealed class DefineDirective(EditionInfo edition, CompilationVariableTable variables, DirectiveEvaluator evaluator,
    DirectiveDiagnostics diag, CompilationInputs inputs)
{
    private enum DefineKind { Value, Off, Parameter }

    /// <summary>Split a <c>&gt;&gt;DEFINE compilation-variable-name [AS] { operand | PARAMETER | OFF } [OVERRIDE]</c>
    /// directive at the DIRECTIVE-SYNTAX level (name / AS / OFF / PARAMETER / OVERRIDE are directive keywords, not
    /// expression syntax); the OPERAND text is handed to the ANTLR fragment parse. §2023:7.3.11.2 makes AS optional and
    /// OVERRIDE a trailing phrase; OFF and PARAMETER are the two operand-less alternatives.</summary>
    /// <remarks><paramref name="define"/>.Name is "" until the first word is a valid
    /// compilation-variable-name, and set on EVERY return after that, a refusal included: the refused directive still names the variable.</remarks>
    private bool TrySplitDefine(string rest, out (string Name, DefineKind Kind, string Operand, bool Override) define,
        out string complaint, out string about)
    {
        define = ("", DefineKind.Value, "", false);
        about = "";   // the word the complaint is about, or empty for one about the directive
        var (name, body) = DirectivePhrase.TakeWord(rest);
        // §2023:7.3.11.2: compilation-variable-name-1 is required, and is ONE word — not a literal, not an expression.
        if (name.Length == 0) { complaint = "no compilation-variable-name-1 is written"; return false; }
        if (!IsCompilationVariableNameShape(name))
        {
            // A word that breaks the position rule is named by it, not by "no word at all".
            about = name;
            complaint = (CobolCharacterRepertoire.SeparatorPositionViolation(name, 2023)
                    ?? (CobolCharacterRepertoire.IsWordShape(name)
                        ? $"'{name}' holds no letter, and a user-defined word that is no paragraph-name, section-name or level-number shall hold at least one ("
                            + edition.CiteRuleFrom2002("§2002:8.3.1.1.1 p5", "§2023:8.3.2.2 p5", y2014: "§2014:8.3.1.1.1 p5") + ")"
                        : $"'{name}' is not a COBOL word"))
                + ", so it cannot be compilation-variable-name-1";
            return false;
        }
        define = (name, DefineKind.Value, "", false);   // the name is valid: any refusal below still names it
        if (DirectivePhrase.Begins(body, "AS", out string afterAs)) body = afterAs;   // AS is not underlined: an optional word (§2023:5.2.3)

        // { value-group [OVERRIDE] | OFF }: OFF is an alternative of the OUTER brace, so neither OVERRIDE nor any other
        // word may follow it (the old trailing-OVERRIDE strip ran before the OFF test and took
        // `OFF OVERRIDE` for OFF).
        if (DirectivePhrase.Begins(body, "OFF", out string after))
        {
            if (after.Length == 0) { define = (name, DefineKind.Off, "", false); complaint = ""; return true; }
            about = after;
            complaint = CobolKeywords.Same(after, "OVERRIDE")
                ? "the OVERRIDE phrase belongs to the value alternative — OFF is an alternative of its own and is not followed by OVERRIDE"
                : $"'{after}' follows OFF, which is an operand by itself";
            return false;
        }

        bool over = DirectivePhrase.Ends(body, "OVERRIDE", out string beforeOverride);
        if (over) body = beforeOverride;
        if (body.Length == 0)
        {
            complaint = over ? "OVERRIDE follows no operand" : "no operand follows the compilation-variable-name";
            return false;
        }
        define = CobolKeywords.Same(body, "PARAMETER")
            ? (name, DefineKind.Parameter, "", over)
            : (name, DefineKind.Value, body, over);
        complaint = "";
        return true;
    }

    /// <summary>A compilation-variable-name is a COBOL user-defined word (§2023:8.3.2.1): word characters — basic letters,
    /// digits, hyphen, underscore and the extended letters — neither beginning nor ending with a
    /// hyphen or underscore, at least one of them a letter (§2023:8.3.2.2). Which extended characters the edition permits is <see cref="CobolWordRule"/>'s.</summary>
    private static bool IsCompilationVariableNameShape(string w) => CobolCharacterRepertoire.IsLetteredWordShape(w);

    /// <summary>Check one <c>&gt;&gt;DEFINE</c> against its general format and, when <paramref name="apply"/> (the
    /// directive is in a compiled branch), apply it to the table. Returns the <see cref="DefineEffect"/>
    /// the compilation-variable timeline records — the name the directive wrote, the operand
    /// as written, and whether the directive was REFUSED (each violation already reported) — or null when the directive
    /// wrote no name that takes effect (an omitted branch, or a name that is no word at all).</summary>
    public DefineEffect? ApplyDefine(string rest, bool apply)
    {
        // The directive's own general format first: every violation names the rule and the directive
        // is not applied, so one malformed line cannot cascade into misleading "undefined variable" errors.
        // ⛔ A refusal still NAMES the variable: it changes no table entry, but it was reported once,
        // here, so it is returned as a refusal and a later operand that names the variable fails silently
        // (CompileTimeExpressionEvaluator's isRefusedName; CobolWordsDirectiveProcessor.Literal) instead of saying
        // that nobody ever wrote the name. A directive in an omitted branch is not applied, so it refuses nothing.
        if (!TrySplitDefine(rest, out var define, out string complaint, out string about))
        {
            diag.DefineMalformed(complaint, about);
            return define.Name.Length > 0 && apply ? DefineEffect.RefusalOf(define.Name) : null;
        }
        var (name, kind, operand, over) = define;
        // §2023:7.3.11.3 SR1 (with §2023:7.3.3 SR7, SR9): the name shall not be a compiler-directive word — the ONE §2023:8.12
        // representation, asked of the same screen the defined condition uses.
        if (CompilerDirectiveWords.IsReserved(name, edition.Year))
        {
            diag.DirectiveWordAsName(name, "a DEFINE directive", edition.Year, CompilerDirectiveWords.Site.Define);
            return apply ? DefineEffect.RefusalOf(name) : null;
        }
        // §2023:8.3.2.1 SR1 of the compilation-variable-name, a user-defined word (§2023:8.3.2.2.3): a word the edition reserves
        // (§2023:8.9) is refused here, where it is written, and every later operand that names it fails silently (the refusal).
        if (diag.IsReservedName(name) && diag.ReservedName(name, "a DEFINE directive"))
            return apply ? DefineEffect.RefusalOf(name) : null;
        // §2023:8.3.2.1 applies to the compilation-variable-name — a word the tree-walk funnel never sees. Checked at
        // the DEFINITION site (the root: an over-long word can never become defined, so a reference-site spelling
        // is already diagnosed as an unknown variable). Report and continue, matching the funnel's posture.
        diag.CompilationVariableName(name);
        if (!apply)
        {
            // A DEFINE in an omitted branch changes nothing, but it is still a directive in the initial source text, so its
            // general format, its name and the syntax of its operand are held to §2023:7.3.11.2 / §2023:7.2.1 like any other's.
            if (kind == DefineKind.Value) evaluator.EvaluateOperandText(operand, $">>DEFINE {name}", compiled: false, defineValue: true);
            return null;
        }
        switch (kind)
        {
            case DefineKind.Off:
                variables.Undefine(name);   // GR2 — undefine
                return new DefineEffect(name, "");
            case DefineKind.Parameter:
            {
                // GR4 — the value is obtained from the operating environment by an implementor-defined method
                // (DOC-A.1-49, docs/CONFORMANCE.md): the environment variable named by the compilation-variable-name in
                // its canonical upper-case spelling — a COBOL word is case-insensitive (§2023:8.3.1), so two spellings of
                // one name read ONE variable. What the text IS — a numeric literal's spelling, one quoted
                // literal, any other text, or no value — is DefineParameterValue's; a numeric or quoted value
                // is then evaluated as the literal it spells, by the path a literal written in the directive takes, so the
                // value, the digit capacity and the screening are that path's. Unavailable ⇒ NOT defined.
                string? env = DefineParameterValue.ParameterText(name, inputs);
                CtValue? pv = null;
                switch (env is null ? ParameterValueForm.NoValue : DefineParameterValue.Classify(env))
                {
                    case ParameterValueForm.Alphanumeric:
                        pv = CtValue.Alphanumeric(env!);
                        break;
                    case ParameterValueForm.NumericLiteral or ParameterValueForm.QuotedLiteral:
                        if (evaluator.EvaluateOperandText(env!, $">>DEFINE {name} AS PARAMETER", compiled: true) is not { } literal)
                            return DefineEffect.RefusalOf(name);
                        pv = literal;
                        break;
                }
                // SR2 applies to the PARAMETER alternative like every other: without OVERRIDE, a name
                // already defined may be redefined only to the SAME value, and "no value" is not the same value.
                if (pv is null && !over && variables.ValueOf(name) is not null) diag.Report1618(name);
                if (pv is null) { variables.Undefine(name); return new DefineEffect(name, ""); }
                AssignDefine(name, pv, over);
                return new DefineEffect(name, "");
            }
            default:
                if (evaluator.EvaluateOperandText(operand, $">>DEFINE {name}", compiled: true, defineValue: true) is not { } v)
                    return DefineEffect.RefusalOf(name);
                AssignDefine(name, v, over);
                return new DefineEffect(name, operand);
        }
    }

    /// <summary>Bind <paramref name="name"/> to <paramref name="newVal"/>, enforcing §2023:7.3.11.3 SR2: without the
    /// OVERRIDE phrase a compilation variable already defined (and not OFF'd) may be redefined only to the SAME
    /// value (category-aware value equality — <c>AS 1</c> / <c>AS 01</c> / <c>AS 1.0</c> are the same). A differing
    /// no-OVERRIDE redefinition is COBOL1618 (superset-continue: the new value still binds).</summary>
    private void AssignDefine(string name, CtValue newVal, bool over)
    {
        if (!over && variables.ValueOf(name) is { } existing && !existing.Equals(newVal))
            diag.Report1618(name);
        variables.Define(name, newVal);
    }
}
