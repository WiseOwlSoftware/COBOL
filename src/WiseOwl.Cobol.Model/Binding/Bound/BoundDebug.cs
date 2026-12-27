// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

/// <summary>One <c>USE FOR DEBUGGING ON procedure-name / ALL PROCEDURES</c> subject procedure (X3.23-1985 debug
/// module; deleted 2002, absent ISO 2023, modeled only at <c>--std 85</c>). The emitter
/// injects, at <paramref name="SubjectPc"/>'s dispatcher entry, a call that space-fills DEBUG-ITEM, sets
/// DEBUG-LINE (<paramref name="SourceLine"/>) / DEBUG-NAME (<paramref name="SubjectName"/>) / DEBUG-CONTENTS (the
/// transfer cause), then runs the debugging declarative body over the bounded pc range
/// [<paramref name="SectionStartPc"/>..<paramref name="SectionEndPc"/>]. A subject is never in a debugging section: a
/// debugging declarative is never debugged, matching ALL PROCEDURES's exclusion of the debugging sections themselves; a
/// USE procedure of another declarative section is a subject
/// (§1985:XV.3.2.4 GR21). A SECTION subject (<paramref name="IsSection"/>) triggers at the section's first pc, named by the
/// section; a paragraph subject at its own pc: one procedure-name is one trigger point, so several subjects share a pc
/// (a section and its first paragraph). A section subject runs only when control reaches the section from outside it (<paramref name="SubjectEndPc"/>
/// is the section's last pc, -1 for a paragraph subject): a transfer from one of its own paragraphs, a loop back to its first paragraph,
/// is no new execution of the section (§1985:XV.3.2.4 GR3a). The data-name, ALL REFERENCES OF and cd-name
/// targets are <see cref="BoundDebugTarget"/>s, and so is the file-name target.</summary>
public sealed record BoundDebugSubject(
    int SubjectPc,
    string SubjectName,
    int SourceLine,
    int SectionStartPc,
    int SectionEndPc,
    bool IsSection = false,
    int SubjectEndPc = -1)
{
    /// <summary>Whether one of <paramref name="subjects"/> lies in the declaratives portion, which precedes
    /// <paramref name="entryPc"/>: a USE procedure, whose execution a statement causes (§1985:XV.3.2.4 GR21), so each
    /// statement carries the DEBUG-LINE that cause reports (<see cref="BoundStatement.DebugLine"/>).</summary>
    public static bool AnyUseProcedure(IReadOnlyList<BoundDebugSubject> subjects, int entryPc) => subjects.Any(s => s.SubjectPc < entryPc);
}

/// <summary>The kind of a <see cref="BoundDebugTarget"/> (X3.23-1985 USE FOR DEBUGGING general format).</summary>
public enum DebugTargetKind
{
    /// <summary><c>USE FOR DEBUGGING ON identifier-1</c> - general rule 6: the section runs after a statement that changes the item.</summary>
    DataName,
    /// <summary><c>USE FOR DEBUGGING ON ALL REFERENCES OF identifier-1</c> - general rule 5: the section runs after every statement
    /// that explicitly references the item.</summary>
    AllReferences,
    /// <summary><c>USE FOR DEBUGGING ON cd-name-1</c> - general rule 8: the section runs after the communication statements it lists.</summary>
    CdName,
    /// <summary><c>USE FOR DEBUGGING ON file-name-1</c> - general rule 2: the section runs after the OPEN, CLOSE, READ, DELETE and START
    /// that reference the file.</summary>
    FileName,
}

/// <summary>One <c>USE FOR DEBUGGING</c> target that is a data item, a communication description or a file, with the debugging section
/// it runs (X3.23-1985 debug module general rules 2, 5, 6 and 8). <paramref name="Name"/> is what
/// DEBUG-NAME holds (general rule 13): the name as written, its qualifiers joined by OF or IN. Exactly one of
/// <paramref name="Item"/> (the data item), <paramref name="CdKey"/> (the communication description's key) and <paramref name="File"/>
/// (the file) is set, by <paramref name="Kind"/>. The section runs over the bounded pc range [<paramref name="SectionStartPc"/>..<paramref name="SectionEndPc"/>].
/// <paramref name="Register"/> is set when identifier-1 is a runtime-sourced counter register (LINAGE-COUNTER, LINE-COUNTER, PAGE-COUNTER), which is
/// no <see cref="Place"/>: the <see cref="BoundLinageCounterRef"/> or <see cref="BoundReportCounterRef"/> a statement's read of that register binds to
/// (<see cref="BoundReferences"/> yields it as a register reference), the identity the planner matches and DEBUG-CONTENTS reads. A PAGE-COUNTER target
/// also carries <paramref name="Item"/>, the report's counter item, which the receiving <see cref="ReportPageCounterPlace"/> of a store names.</summary>
public sealed record BoundDebugTarget(
    DebugTargetKind Kind,
    string Name,
    DataItem? Item,
    string? CdKey,
    int SectionStartPc,
    int SectionEndPc,
    FileModel? File = null,
    BoundExpr? Register = null)
{
    /// <summary>Whether <paramref name="read"/> is a read of the counter register this target names: the same file's LINAGE-COUNTER, or the same
    /// report's LINE-COUNTER or PAGE-COUNTER.</summary>
    public bool NamesRegister(BoundExpr read) => (Register, read) switch
    {
        (BoundLinageCounterRef mine, BoundLinageCounterRef theirs) => ReferenceEquals(mine.File, theirs.File),
        (BoundReportCounterRef mine, BoundReportCounterRef theirs) => ReferenceEquals(mine.Report, theirs.Report) && mine.IsPage == theirs.IsPage,
        _ => false,
    };
}

/// <summary>When a <see cref="DebugFire"/> runs relative to the statement it was planned for (X3.23-1985 USE FOR DEBUGGING general
/// rules 5, 6 and 8).</summary>
public enum DebugWhen
{
    /// <summary>Immediately after the statement (rule 5 d, rule 6 c, rule 8).</summary>
    After,
    /// <summary>After the verb's own action and before the imperative statements of its conditional phrases: a RECEIVE that took
    /// its data (rule 8 b: "that does not result in the execution of the NO DATA imperative-statement"). The verb's emitter lands it.</summary>
    AfterAction,
    /// <summary>Immediately before the I-O of a WRITE or REWRITE and after the implicit move of its FROM phrase (rule 5 a, 6 a). The
    /// verb's emitter lands it.</summary>
    BeforeIo,
    /// <summary>Immediately before the statement transfers control (rule 5 b: GO TO DEPENDING ON).</summary>
    Before,
    /// <summary>After each initialization of a PERFORM VARYING or AFTER level's induction variable (rule 5 c, 6 b).</summary>
    LoopInit,
    /// <summary>After each modification of a PERFORM VARYING or AFTER level's induction variable (rule 5 c, 6 b).</summary>
    LoopAugment,
    /// <summary>After each evaluation of a PERFORM UNTIL, VARYING or AFTER level's condition (rule 5 c, 6 b).</summary>
    LoopTest,
}

/// <summary>One run of a debugging section that a statement causes: <paramref name="Target"/> is the USE target,
/// <paramref name="Referenced"/> the place through which the statement references it (DEBUG-CONTENTS reads it, DEBUG-SUB-n are its
/// occurrence numbers), <paramref name="When"/> the moment, and <paramref name="Level"/> the PERFORM level a loop-phase fire belongs to.
/// <paramref name="Phrases"/> are the indices (<see cref="IBoundEvaluatedPhrases"/>) of the conditional phrases the referenced operand is written in, or null when
/// the statement evaluates the operand outright: the section runs only when one of those phrases was evaluated (rules 5 and 6: "If identifier-1 is
/// specified in a phrase that is not executed or evaluated, the associated debugging section is not executed"). A file-name fire references no
/// place: <paramref name="Referenced"/> is null and <paramref name="Contents"/> says what DEBUG-CONTENTS holds (general rule 23 c and d).
/// <paramref name="WhenStored"/>: the fire of the item alone (general rule 6 c: the statement "causes the content of the data item … to be changed"), which an
/// ON SIZE ERROR path that left the item unchanged does not cause (§1985:VI.6.4.2): it runs only when the statement stored into the item.</summary>
public sealed record DebugFire(BoundDebugTarget Target, Place? Referenced, DebugWhen When, int Level = 0, IReadOnlyList<int>? Phrases = null,
    DebugContents Contents = DebugContents.Referenced, bool WhenStored = false);

/// <summary>What DEBUG-CONTENTS holds for a <see cref="DebugFire"/> (X3.23-1985 USE FOR DEBUGGING general rules 23 and 24).</summary>
public enum DebugContents
{
    /// <summary>The image of <see cref="DebugFire.Referenced"/>: the data item (rule 24 c) or the cd-name's area (rule 23 e).</summary>
    Referenced,
    /// <summary>The file's record area: "For READ, DEBUG-CONTENTS contains the entire record read" (rule 23 c).</summary>
    FileRecord,
    /// <summary>Spaces: "For all other references to file-name-1, DEBUG-CONTENTS contains spaces" (rule 23 d).</summary>
    Spaces,
    /// <summary>The storage image of a counter register (<see cref="BoundDebugTarget.Register"/>): "the content of the data item referenced by
    /// identifier-1" (rule 24 c), which no place stands for.</summary>
    Register,
}

/// <summary>A statement that causes debugging sections to run (X3.23-1985 USE for debugging general rules 5-8).
/// Made by <c>StatementBinder.BindStatement</c>, the one funnel every statement passes through, exactly when a data-name,
/// ALL REFERENCES OF or cd-name target is referenced by the statement itself, a statement nested in it is a statement of its own
/// (rule 7: "each individual occurrence of an imperative verb identifies a separate statement for the purpose of debugging") and
/// carries its own node. The planner (<c>DebugTriggerPlanner</c>) decides every <see cref="DebugFire"/>; the emitter only places them.
/// A program without such a target carries no node.
///
/// <para>The references a fire describes are identified once, when the statement begins (§1985:IV.4.3.8: a subscript is "evaluated only once as the first operation of the
/// execution of that statement"; §1985:XV.3.2.4 GR14 and GR24): <see cref="Identify"/> is the identification point (<see cref="BoundIdentify"/>) that evaluates each
/// run-time address fragment of those references into a statement local before anything of the statement runs, and every <see cref="DebugFire.Referenced"/> reads the
/// locals. <see cref="Identifications"/> holds, for each reference the statement itself holds, what a rule that identifies it again reads or runs.</para></summary>
public sealed record BoundDebugTriggered(BoundStatement Inner, IReadOnlyList<DebugFire> Fires, int SourceLine) : BoundStatement, IBoundStatementLayer
{
    /// <inheritdoc/>
    public IEnumerable<BoundStatement> Layered() => [Inner];

    /// <inheritdoc/>
    public BoundStatement MapLayered(Func<BoundStatement, BoundStatement> map) => this with { Inner = map(Inner) };

    /// <summary>The statement-start identification of the fires' references; null when no fire's reference holds a run-time fragment.</summary>
    public BoundIdentify? Identify { get; init; }

    /// <summary>The re-identifications of the references the statement holds; empty when <see cref="Identify"/> is null.</summary>
    public IReadOnlyList<DebugIdentification> Identifications { get; init; } = [];
}

/// <summary>One reference of a debug-triggering statement identified again (§1985:IV.4.3.8, "unless otherwise specified by the rules for a statement"): <paramref name="Written"/> is the
/// place the statement holds (by reference identity), <paramref name="AtStore"/> that place with each run-time fragment assigned into the local its statement-start
/// identification evaluated it into (<see cref="IdentifyingLocal"/>), the place a verb whose rules identify a receiver "immediately before the data is moved to the respective
/// data item" (§1985:VI.6.19.4 GR2; §1985:VI.6.4.6 GR2; §1985:VI.6.11.4 GR4; §1985:VI.6.23.4 GR3d) stores through, so the store and the section share one identification, and
/// <paramref name="Again"/> the step that assigns those locals where an implicit statement of its own begins (INITIALIZE's, §2023:14.9.20.4 GR3).</summary>
public sealed record DebugIdentification(Place Written, Place AtStore, BoundIdentify Again);
