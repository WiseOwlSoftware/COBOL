// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Compiler.Binding;               // EditionContext
using WiseOwl.Cobol.Editions;               // IDiagnosticSink / EditionDiagnostic / DiagnosticSeverity
using WiseOwl.Cobol.Editions.Diagnostics;   // DiagnosticCatalog
using WiseOwl.Cobol.Frontend.Parsing;     // CobolParserCore

namespace WiseOwl.Cobol.Compiler.Validation;

/// <summary>
/// The LEVEL-NUMBER pass — ISO §2023:13.18.33 (the level-number clause) and the two §2023:13.16.3 rules that state the same
/// obligation at the data description entry. A SIBLING to <see cref="ExpressionFormationPass"/> on that pass's own
/// stated precedent ("giving non-edition syntax-rule conformance its own home is also what makes the NEXT such rule
/// automatic instead of adding a fourth place to remember").
///
/// <para><b>What it fixes.</b> Before it, a level-number was screened NOWHERE in the typed-native front end.
/// <c>DataBinder</c> read the number with a bare <c>int.TryParse</c> and no test of any kind, so <c>78 K VALUE 5.</c>
/// (a MicroFocus/GnuCOBOL extension ISO does not define) bound as a memberless GROUP nested under whatever entry
/// preceded it — because 78 exceeds every open level — compiled clean in the strict <c>--std 2023</c> lane, and
/// threw <c>NotImplementedCobolFeatureException</c> at RUN time on any numeric use. §2023:4.2.2 requires "a warning
/// mechanism … to indicate violations of the general formats and the explicit syntax rules" at COMPILE time; a
/// run-time abort is not that. <c>50 BAD PIC X(3).</c> and a twelve-digit level ran clean too, and on the FORMAT
/// axis <c>05 R RENAMES A THRU B.</c> reached the emitter and produced uncompilable C#.</para>
///
/// <para><b>Two axes, one screen.</b> A level-number is constrained by the SECTION its entry lives in
/// (§2023:13.18.33.3, four different sets — 77 is legal in working-storage and illegal in a record area) and,
/// independently, by the general FORMAT the entry is written in (§2023:13.18.33.4 GR2b/GR2c: 66 "may be used only as
/// described by the renames format", 88 "only … the condition-name format or the validation format"; §2023:13.16.3 SR1:
/// a format-1 entry's "Level-number may be 77 or 1 through 49"; §2023:13.16.3 SR2: a 77 entry shall carry the data-name
/// format of the entry-name clause). Both axes ask one question about one token, so both live here. The format
/// axis is decided from the entry BODY and never from the level-number — see <see cref="EntryBodyForm"/>.</para>
///
/// <para><b>Why a pass and not a check in <c>DataBinder</c>.</b> Several grammar rules spell a <c>levelNumber</c>
/// and they reach different binders: <c>dataDescriptionEntry</c> → <c>DataEntryBinder.BindEntries</c>,
/// <c>reportGroupEntry</c> → <c>ReportSectionBinder.BindReportGroups</c>, <c>screenDescriptionEntry</c> →
/// <c>ScreenSectionBinder</c>. A further rule that reaches NO binder at all
/// would silently lose its entries. Writing the test at each site would be one
/// copy of one rule per site with the next site guaranteed to be forgotten (the two-arm-dispatch shape this
/// repo reproduces most often). One traversal over the ONE grammar node that carries a level-number screens every
/// arm that exists and every arm that will exist, and <c>LevelNumberArmDriftTests</c> fails the moment the grammar
/// adds one the classifier does not know.</para>
///
/// <para><b>Why it runs BEFORE binding.</b> The rules are pure syntax — they read a token, the section ancestry
/// and the entry body, and need nothing the binder produces. Running first means the user sees the level-number
/// error instead of the cascade a phantom nesting produces downstream, and no bind-time failure on the malformed
/// structure can preempt it. The three post-bind sibling passes run late because they consume the bound model;
/// this one has no such reason to wait.</para>
///
/// <para><b>Why it is not edition-gated and not dialect-gated.</b> Every set here is the same in COBOL-85, 2002,
/// 2014 and 2023 — neither clause carries an <c>introducedIn</c> — so this is not an edition gate (the negative
/// goldens assert all four editions reject). And <c>--permissive</c> softens exactly one verdict,
/// <c>ConstructAvailability.Removed</c> → Warning, the migration mode for constructs an edition REMOVED; a level
/// number ISO never defined is not a removed construct, so there is no permissive arm to write. Same reasoning,
/// measured the same way, as <see cref="ExpressionFormationPass"/>.
/// What the edition changes is the CITATION: the format-axis messages name the rule of the edition in force
/// (§1985:VI.5.3.2 and VI.5.3.3 SR1 at COBOL-85, §2023:13.16 and §2023:13.18.33.4 from 2002; kb/Work PB4950), which is why the pass is
/// handed the <see cref="EditionInfo"/>.</para>
/// </summary>
internal sealed class LevelNumberPass(IDiagnosticSink sink, EditionInfo edition) : IRuleWalkParticipant
{
    private IDiagnosticSink Sink { get; } = sink;

    /// <summary>ISO §2023:8.3.2.2.13 — "A level-number, expressed as a one-digit or two-digit number".</summary>
    private const int MaxLevelNumberDigits = 2;

    /// <summary>The screen of every level-number in the group's raw parse tree, for the fused pre-bind walk.</summary>
    internal static LevelNumberPass For(WiseOwl.Cobol.Compiler.Binding.EditionContext edition) => new(edition, edition.Edition);

    public void Register(FusedRuleWalk.RuleSetBuilder rules) => rules.On<CobolParserCore.LevelNumberContext>(OnLevelNumber);

    /// <summary>ISO §2023:13.18.33.3 SR2 / SR4 / SR5 / SR6 (the section axis) and, for a data description entry,
    /// §2023:13.18.33.4 GR2b/GR2c + §2023:13.16.3 SR1/SR2 (the format axis).</summary>
    private bool OnLevelNumber(CobolParserCore.LevelNumberContext ctx)
    {
        if (LevelNumberRules.Classify(ctx) is { } armKind)
        {
            string text = ctx.GetText();
            // A level-number too large to be an int (a twelve-digit literal parses as INTEGERLIT and would
            // become a silent `lvl = 0` in DataBinder) is out of range for every arm by definition, so the
            // unparseable case takes the same diagnostic rather than a second mechanism.
            int? value = ctx.Value();   // the ONE reader: null for a digit run beyond an int
            bool known = value is not null;
            int level = value ?? 0;
            var arm = LevelNumberRules.For(armKind);
            // ⛔ THE SPELLING IS PART OF THE RULE. §2023:8.3.2.2.13: "A level-number, expressed as a
            // one-digit or two-digit number" — and §2023:13.18.33.3 SR3 grants exactly one leading-zero form, "A
            // level-number in the range of 1 through 9 may be specified as 01 through 09". `001` has the VALUE 1
            // and is no level-number at all, so the value test below cannot see it; the grammar's INTEGERLIT takes
            // any digit run, which is why the length is asked here, in the one place every arm's level-number passes.
            if (text.Length > MaxLevelNumberDigits)
                Report(ctx, DiagnosticCatalog.LevelNumberOutOfRange, text,
                    edition.Cite(
                        "a level-number is expressed as a one or two digit number, and a level-number in the "
                        + "range of 1 through 9 may be written either as a single digit or as a zero followed by a significant digit (§1985:III.2)",
                        "a level-number is expressed as a one-digit or two-digit number, and a level-number in the "
                        + "range of 1 through 9 may be specified as 01 through 09 (ISO §2023:8.3.2.2.13, §2023:13.18.33.3 SR3)",
                        y2002: "a level-number is expressed as a one-digit or two-digit number, and a level-number in the "
                        + "range of 1 through 9 may be specified as 01 through 09 (ISO §2002:8.3.1.1.1.13, §2002:13.16.31.2 SR3)",
                        y2014: "a level-number is expressed as a one-digit or two-digit number, and a level-number in the "
                        + "range of 1 through 9 may be specified as 01 through 09 (ISO §2014:8.3.1.1.1.13, §2014:13.18.33.2 SR3)"));
            else if (!known || !arm.Permits(level))
                Report(ctx, DiagnosticCatalog.LevelNumberOutOfRange, text,
                    $"{arm.RequirementIn(edition)} ({arm.CitationIn(edition)})");
            else if (ctx.Parent is CobolParserCore.DataDescriptionEntryContext entry)
                CheckEntryFormat(ctx, entry, text, level);
        }
        return true;
    }

    /// <summary>The data description entry is the only one of the four arms §2023:13.16.3 and §2023:13.18.33.4 GR2 speak
    /// about — a report group entry, a screen entry and a procedure parameter are not data description entries,
    /// so the format axis stops here rather than being asserted of constructs the clauses never name.</summary>
    private void CheckEntryFormat(CobolParserCore.LevelNumberContext ctx, CobolParserCore.DataDescriptionEntryContext entry, string text, int level)
    {
        switch (LevelNumberRules.BodyForm(entry), level)
        {
            // A §2023:13.10 CONSTANT entry is NOT a §2023:13.16 data description entry — it allocates no storage and is a
            // compile-time substitution — so none of the format rules below speak about it. Its own level rule is
            // §2023:13.10.2, enforced where the constant is bound (ConstantEntryBinder.cs). Without this arm a
            // mis-leveled constant entry would draw a RENAMES-format message about a construct that has no
            // formats, which is a worse diagnostic than none.
            case (EntryBodyForm.Constant, _):
                break;

            // §2023:13.16.2 Format 2 is written `66 data-name-1 RENAMES …`, and §2023:13.18.33.4 GR2b: "Level-number 66 is
            // assigned to identify RENAMES entries and may be used only as described by the renames format of the
            // data description entry." A renames body under any other level would reach the EMITTER and produce
            // uncompilable C# (`_T_0 does not contain a definition for 'R'`).
            case (EntryBodyForm.Renames, not 66):
                Report(ctx, DiagnosticCatalog.LevelNumberEntryFormat, text,
                    "level-number 66 is assigned to identify RENAMES entries and may be used only as described "
                    + "by the renames format of the data description entry, which is written `66 data-name-1 "
                    + $"RENAMES …` ({edition.CiteRule("§1985:VI.5.3.2", "§2023:13.18.33.4 GR2b, §2023:13.16.2 format 2",
                        "§2002:13.16.31.3 GR2b, §2002:13.14.1 format 2", "§2014:13.18.33.3 GR2b, §2014:13.16.1 format 2")})");
                break;

            // §2023:13.18.33.4 GR2b again, the other direction: a level-66 entry that is not a renames entry is a
            // format-1 entry at 66, which §2023:13.16.3 SR1 ("Level-number may be 77 or 1 through 49") forbids.
            case (not EntryBodyForm.Renames, 66):
                Report(ctx, DiagnosticCatalog.LevelNumberEntryFormat, text,
                    "level-number 66 is assigned to identify RENAMES entries and may be used only as described "
                    + "by the renames format of the data description entry; this entry has no RENAMES clause, so "
                    + "it is a format-1 entry, whose level-number may be 77 or 1 through 49 "
                    + $"({edition.CiteRule("§1985:VI.5.3.3 SR1", "§2023:13.18.33.4 GR2b, §2023:13.16.3 SR1",
                        y2002: "§2002:13.16.31.3 GR2b, §2002:13.14.2 SR1",
                        y2014: "§2014:13.18.33.3 GR2b, §2014:13.16.2 SR1")})");
                break;

            // §2023:13.18.33.4 GR2c: "Level-number 88 … may be used only as described by the condition-name format or
            // the validation format of the data description entry." Both formats are `88 [condition-name]
            // value-clause .` — a value clause and nothing else.
            case (not EntryBodyForm.ValueOnly, 88):
                Report(ctx, DiagnosticCatalog.LevelNumberEntryFormat, text,
                    "level-number 88 may be used only as described by the condition-name format " + edition.Choose(
                        "of the data description entry, which is written `88 condition-name-1 value-clause .`",
                        "or the validation format of the data description entry, and both are written `88 [condition-name] value-clause .`")
                    + "; this entry's body is not a value clause alone, so it is "
                    + "a format-1 entry, whose level-number may be 77 or 1 through 49 "
                    + $"({edition.CiteRule("§1985:VI.5.3.2", "§2023:13.18.33.4 GR2c, §2023:13.16.2 formats 3 and 4, §2023:13.16.3 SR1",
                        "§2002:13.16.31.3 GR2c, §2002:13.14.1 formats 3 and 4, §2002:13.14.2 SR1",
                        "§2014:13.18.33.3 GR2c, §2014:13.16.1 formats 3 and 4, §2014:13.16.2 SR1")})");
                break;

            // §2023:13.16.2 Format 3, THE OTHER HALF OF THE ARM ABOVE. That arm asks whether the body
            // is a value clause and nothing else; this asks whether the entry has the NAME its format requires.
            // RENDERED from the printed page (folio 364 / PDF p394, `scripts/render-spec-page.py 394`), because
            // the whole verdict turns on a bracket:
            //     Format 3 (condition-name):  88 condition-name-1 value-clause .      ← NOT bracketed: required
            //     Format 4 (validation):      88 [ condition-name-2 ] value-clause .  ← bracketed: optional
            // Format 4's licence to omit the name is not free-standing: its value-clause is §2023:13.18.63.2's
            // format 5 (content-validation-entry), whose figure ends in a REQUIRED `{ INVALID | VALID }` choice
            // (the transcription's figure note says so in those words, and the phrase has its own grammar rule,
            // `validateValidPhrase`). So a nameless 88 whose VALUE clause carries no VALID/INVALID phrase is
            // neither format, and §2023:13.16.3 SR24 — "Format 3 or 4 is used for each condition-name" — leaves no
            // third possibility.
            // Left unscreened it is accepted at every edition and the entry EVAPORATES: ConditionNameEntryBinder.BindCondition's first
            // statement returns on a missing data-name, so `88 VALUE 1.` parses (VALUE opens the value clause,
            // not the name slot), binds nothing, produces no diagnostic and compiles to a .dll — whatever the
            // programmer meant by it silently gone.
            //
            // ⛔ ONE ARM FOR EVERY FORMAT WITH A NAME SLOT. The obligation is a property of the
            // (level, format) pair and lives in ONE place, LevelNumberRules.EntryNameObligation. Two
            // hand-written arms — 77 and this nameless-88 case — would leave the third format whose name is
            // printed unbracketed, renames, with NONE: `66 RENAMES A THRU B.` and `66 FILLER RENAMES A THRU B.`
            // would compile silently and the entry would evaporate, and so would `88 FILLER VALUE "A".` (FILLER is the
            // entry-name clause's filler format, which only format 1 carries).
            case (_, 66 or 77 or 88) when LevelNumberRules.EntryNameObligation(entry, level, edition) is { } requirement:
                Report(ctx, DiagnosticCatalog.LevelNumberEntryFormat, text, requirement);
                break;
        }
    }

    private void Report(CobolParserCore.LevelNumberContext ctx, DiagnosticDescriptor descriptor, string text,
        string requirement)
    {
        string where = $"level-number {text} on '{LevelNumberRules.EntryName(ctx.Parent)}'";
        Sink.Report(new EditionDiagnostic(descriptor.Code, DiagnosticSeverity.Error, descriptor.Id,
            $"{where}: {requirement}", where, descriptor.IsoSection));
    }
}
