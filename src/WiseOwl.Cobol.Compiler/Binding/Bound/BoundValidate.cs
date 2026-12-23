// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

// The VALIDATE statement's bound node (ISO/IEC 1989:2023 §2023:14.9.50; ISO/IEC 1989:2002 §14.8.46; docs/rearchitecture/DESIGN-validate-facility.md).
// Expanded at BIND time as INITIALIZE is (BoundInitialize): the binder walks the operand's elements and binds each stage's test as a
// BoundCondition, so the emitter renders five passes over one element list and owns no rule of its own.

/// <summary>One <c>VALIDATE identifier-1</c> (§2023:14.9.50.4 GR3: a statement naming several identifiers is the same as one statement per
/// identifier, in order, so the binder emits one node per identifier-1 in a <c>BoundImplicitSeries</c>). <see cref="Written"/> is identifier-1 as
/// the statement wrote it — the one operand the statement explicitly references; <see cref="Steps"/> are "the elements of the operand"
/// (GR2: the operand and every subordinate item except those of class index, object or pointer), in definition order, each carrying the
/// tests of the stages that apply to it (GR4), a table's elements inside the loop over its occurrences (GR7 b). <see cref="Defaults"/> are the
/// default values the later stages read (<see cref="ValidateDefault"/>), each established once, ahead of stage one. <see cref="Activates"/> is true when a
/// condition the stages evaluate activates a function or a method (§2023:8.4.3.2.4 GR1: its value "is determined when the function is referenced at
/// runtime"): the stages then run whether or not an exception-name of the facility is enabled, since the activation is an effect of its own.
/// <see cref="VaryingRecordFile"/> is the file whose record identifier-1 references, in whole or in part, when that file's RECORD clause has the
/// VARYING phrase with a DEPENDING phrase: identifier-1 is then "processed by the VALIDATE statement as though filled or extended on the right, as
/// applicable, by spaces" (GR8) beyond the record length the DEPENDING item holds; null otherwise. <see cref="Statuses"/> are stage five's updates
/// (GR6 e): every data description entry whose VALIDATE-STATUS clause has a FOR phrase that references an element of the operand, "in the order in
/// which their data description entries are specified in the data division" (<see cref="ValidateStatusEntry"/>).
/// <para><see cref="Counts"/> fill the statement's hold of each occurs-depending table's number of occurrences (GR7 c: the value of the DEPENDING
/// item "establishes, for this and all subsequent stages of processing of the current VALIDATE statement, the number of occurrences of the data
/// item to be processed") from the DEPENDING item as the statement begins, ahead of everything else it does, so a reference made before stage
/// one meets the table reads a value the statement holds; stage one evaluates the DEPENDING item again where it meets the table
/// (<see cref="ValidateLoop.Hold"/>). Every place of the statement reads the hold, never the DEPENDING item (<c>PlaceBuilder.HoldingCounts</c>).</para></summary>
public sealed record BoundValidate(Place Written, IReadOnlyList<ValidateStep> Steps, IReadOnlyList<ValidateDefault> Defaults, bool Activates,
    FileModel? VaryingRecordFile, IReadOnlyList<ValidateStatusEntry> Statuses, IReadOnlyList<BoundStatement> Counts)
    : BoundStatement, IBoundImplicitOperands
{
    /// <summary>Every element of the operand, the loops' bodies included, in definition order (<see cref="ValidateStep.Elements"/>). A method,
    /// not a property: a derived answer, which no generated walk reads (the value walk reads <see cref="Steps"/>).</summary>
    public IEnumerable<ValidateElement> Elements() => Steps.SelectMany(s => s.Elements());

    /// <summary>The places of the expansion that the program did not write in the statement: every element below <see cref="Written"/>, and every
    /// identifier-1 of a DESTINATION clause its elements carry (written in the data division, §2002:13.16.17).</summary>
    public IEnumerable<object> ImplicitOperands
    {
        get
        {
            foreach (var element in Elements())
            {
                if (!ReferenceEquals(element.Place, Written)) yield return element.Place;
                foreach (var move in element.FromActual ?? []) foreach (var receiver in move.Targets) yield return receiver;   // a DESTINATION clause's identifier-1 (stage two)
            }
            foreach (var entry in Statuses)   // the subject of a VALIDATE-STATUS entry (stage five)
                foreach (var clause in entry.Clauses) foreach (var receiver in clause.Move.Targets) yield return receiver;
        }
    }
}

/// <summary>The default value of one element of the operand (§2002:13.16.16.3 GR2, GR3), held in a temporary of the element's description
/// (<see cref="Held"/>): "The data item itself remains unchanged", so a later stage that reads the default reads the temporary. <see cref="FromClause"/>
/// moves the DEFAULT clause's literal or identifier there, <see cref="Initialize"/> gives it the implicit INITIALIZE value (GR3, and DEFAULT NONE, GR4);
/// exactly one is present. <see cref="Reads"/> runs first: the identifier's identification (a subscript computed into a temporary) and, where the
/// identifier is an earlier element of the operand (§2023:14.9.50.4 GR10's exception) or its identification names one, the steps that select the
/// value a reference to that element reads, its own default where that is established and its content otherwise (§2023:13.18.17.4 GR1: "any subsequent reference to that data item ...
/// uses the default value"); empty otherwise. A default whose identifier is or names a VARYING counter is filled at each occurrence of each stage
/// (<see cref="ValidateLoop.Establishes"/>); every other one does not depend on the occurrence, so one temporary serves every occurrence of a table's
/// element, filled once, ahead of stage one, where nothing of the statement has run yet, or, where the identifier reads such a default of an earlier
/// element, at its own element's place in stage one (<see cref="ValidateEstablish"/>): stage one establishes it where GR1's circumstance holds,
/// which each reader asks per occurrence.</summary>
public sealed record ValidateDefault(Place Held, IReadOnlyList<BoundStatement> Reads, BoundMove? FromClause, BoundInitialize? Initialize);

/// <summary>One counter of a table's VARYING clause as one VALIDATE statement establishes it (§2023:13.18.64.4 GR3): <see cref="Counter"/> the local
/// every reference to it reads (<see cref="BoundVaryingCounterRef"/>), named by the backend; <see cref="From"/> arithmetic-expression-1, moved to it for
/// the first occurrence (null: 1, GR3 a); <see cref="By"/> arithmetic-expression-2, added to it for each later occurrence (null: 1, GR3 b). Each
/// expression is bound for the statement, with the functions it activates carried as its own evaluation (<see cref="BoundUdfEvaluatedExpr"/>), since
/// it is evaluated at each occurrence of each stage. A noninteger value is EC-VALIDATE-VARYING (GR6). <see cref="Name"/> is data-name-1, for a
/// message.</summary>
public sealed record ValidateCounter(MethodLocal Counter, string Name, BoundExpr? From, BoundExpr? By);

/// <summary>One step of an expanded VALIDATE operand: an element, or the loop over one table dimension. A <c>[BoundNode]</c> CONTAINER root:
/// the generated <c>IValidateStepVisitor&lt;T&gt;</c> is the one dispatch over its leaves, and the generated value walk reads
/// each element's test through it.</summary>
[BoundNode]
public closed record ValidateStep
{
    /// <summary>The elements of this step, a loop's body included, in definition order.</summary>
    public abstract IEnumerable<ValidateElement> Elements();

    /// <summary>The present subjects of this step (<see cref="ValidatePresent"/>), itself and those below it, in definition order.</summary>
    public abstract IEnumerable<ValidatePresent> PresentSubjects();

    /// <summary>The table loops of this step (<see cref="ValidateLoop"/>), itself and those below it, in definition order.</summary>
    public abstract IEnumerable<ValidateLoop> Loops();

    /// <summary>The default values stage one establishes as it walks (<see cref="ValidateLoop.Establishes"/>,
    /// <see cref="ValidatePinned.Establishes"/>, <see cref="ValidateEstablish"/>) in this step and those below it, in definition order.</summary>
    public abstract IEnumerable<ValidateDefault> OccurrenceDefaults();
}

/// <summary>One element of a VALIDATE operand. <see cref="FormatValid"/> is stage one's test (§2023:14.9.50.4 GR6 a: "Each elementary data item is
/// checked for compatibility with the PICTURE, SIGN, and USAGE clauses, as applicable"), true when the content is valid for the item's description;
/// null for an element every content suits (an alphanumeric item, a group). Only an element with a stage to take part in is bound.
/// <para>An element whose entry wrote a DESTINATION clause (§2002:13.16.17) carries stage two, reading its default value from the statement's
/// <see cref="ValidateDefault"/> of the element. <see cref="DefaultApplies"/> is §2002:13.16.16.3 GR1's circumstance, read per occurrence: the
/// element is invalid on format, or is a display or national item, an alphanumeric group or a national group that contains all spaces.
/// <see cref="FromActual"/> moves the item's content to every identifier-1 of the clause in the order written (§2002:13.16.17.3 GR2, GR6) and
/// <see cref="FromDefault"/> its default value (GR3); with DEFAULT NONE and a default established the receivers are unchanged (GR4).</para>
/// <para><see cref="ContentValid"/> is stage three's test (§2002:14.8.46.3 GR6c), true when the element is valid on content: every CLASS test that
/// applies to it (its own entry's, and for an elementary item a group's above it within the operand, §2002:13.16.11.3 GR4) and the value sets of
/// the content-validation entries that follow its entry (§2002:13.16.61.3 GR22 to GR24), read from the default value stage one established where
/// §2002:13.16.16.3 GR1's circumstance holds and that value can differ from the content. Null for an element with no content check. An elementary
/// item invalid on format does not undergo it (§2002:14.8.46.3 GR5): the emitter asks <see cref="FormatValid"/> first.</para>
/// <para><see cref="RelationInvalid"/> is stage four's test (§2002:14.8.46.3 GR6d), true when the element is invalid on relation: the conditions of
/// its entry's INVALID clauses joined by OR (GR6d: "as though a single INVALID clause had been specified using a condition made by writing each of
/// the original conditions in parentheses joined by the logical connector OR"). It takes effect only when the element's indicator is still valid
/// (§2002:13.16.29.3 GR2): the emitter reads the occurrence's indicator, or the answer stage three recorded for it, before the test, and asks
/// <see cref="FormatValid"/> and <see cref="ContentValid"/> only where no stage before it did. Null for an element with no INVALID clause.</para>
/// <para>A WHEN phrase's condition in <see cref="ContentValid"/> and each condition in <see cref="RelationInvalid"/> read, for a reference to an element
/// of the operand, the default value of <see cref="BoundValidate.Defaults"/> where §2002:13.16.16.3 GR1's circumstance holds for the occurrence the
/// reference names (<c>ValidateDefaultReads</c>).</para></summary>
public sealed record ValidateElement(Place Place, BoundCondition? FormatValid,
    BoundCondition? DefaultApplies = null, IReadOnlyList<BoundMove>? FromActual = null,
    IReadOnlyList<BoundMove>? FromDefault = null, BoundCondition? ContentValid = null, BoundCondition? RelationInvalid = null) : ValidateStep
{
    /// <summary>True when the element takes part in stage two (input distribution, §2002:14.8.46.3 GR6b).</summary>
    public bool Distributes => FromActual is not null;

    /// <inheritdoc/>
    public override IEnumerable<ValidateElement> Elements() => [this];

    /// <inheritdoc/>
    public override IEnumerable<ValidatePresent> PresentSubjects() => [];

    /// <inheritdoc/>
    public override IEnumerable<ValidateLoop> Loops() => [];

    /// <inheritdoc/>
    public override IEnumerable<ValidateDefault> OccurrenceDefaults() => [];
}

/// <summary>One OCCURS dimension below identifier-1 (§2023:14.9.50.4 GR7 b: "each occurrence of the data item to be processed independently of the
/// other occurrences at all five stages"): <see cref="Body"/> once per occurrence 1..<see cref="Count"/>, the count being the table's current number of
/// occurrences (the fixed count, or the value of the DEPENDING item, GR7 c; <c>OccurrenceCounts.Current</c>). <see cref="Var"/> is the loop counter by
/// its identity (<see cref="MethodLocal"/>): the backend names it.
/// <para><see cref="Counters"/> are the counters the table's VARYING clause declares (§2002:13.16.62; §2023:13.18.64), in the order written: GR7 b
/// "any number of counters, defined as data-names in the VARYING clause, are initially set and implicitly incremented for each occurrence, whenever
/// the repeating data item is processed", and §2023:13.18.64.4 GR3 establishes them "for each repetition of the associated data item during each
/// stage", so every stage's loop declares them and sets them at the start of each occurrence, before the body reads them.
/// <see cref="Establishes"/> are the default values of the elements of <see cref="Body"/> whose DEFAULT identifier names such a counter: the value
/// depends on the occurrence, so it is established again at the start of each occurrence of each stage, after the counters, where a default
/// that depends on no occurrence is established once ahead of stage one (<see cref="BoundValidate.Defaults"/>).</para>
/// <para><see cref="Hold"/> is, for an occurs-depending table, the evaluation of its DEPENDING item "as soon as the clause is encountered during the
/// format validation stage" (GR7 c): stage one runs it where it meets the table, ahead of the loop, and every later stage reads what it held.
/// <see cref="Count"/> then reads the statement's hold (<see cref="BoundValidate.Counts"/>), as does every group operand the table lies in. A
/// DEPENDING item that is an element of the operand is read as a condition reads it, its default where stage one established one (§2023:13.18.17.4
/// GR1). Empty for any other table. A loop with a hold is kept when its body is empty: the hold is the step stage one takes.</para></summary>
public sealed record ValidateLoop(MethodLocal Var, AllCount Count, IReadOnlyList<ValidateStep> Body, IReadOnlyList<ValidateCounter> Counters,
    IReadOnlyList<ValidateDefault> Establishes, IReadOnlyList<BoundStatement> Hold) : ValidateStep
{
    /// <inheritdoc/>
    public override IEnumerable<ValidateElement> Elements() => Body.SelectMany(s => s.Elements());

    /// <inheritdoc/>
    public override IEnumerable<ValidatePresent> PresentSubjects() => Body.SelectMany(s => s.PresentSubjects());

    /// <inheritdoc/>
    public override IEnumerable<ValidateLoop> Loops() => [this, .. Body.SelectMany(s => s.Loops())];

    /// <inheritdoc/>
    public override IEnumerable<ValidateDefault> OccurrenceDefaults() => [.. Establishes, .. Body.SelectMany(s => s.OccurrenceDefaults())];
}

/// <summary>The occurrence identifier-1's subscript pins in one table it lies in whose entry wrote a VARYING clause (§2023:14.9.50.4 GR7a:
/// "the value of the subscript or subscripts shall specify the particular occurrence of the data item to be processed"), with the steps below it
/// (<see cref="Body"/>), processed once. Its <see cref="Counters"/> hold the values §2023:13.18.64.4 GR3 gives that occurrence, "established for
/// each repetition of the associated data item": at each stage they are set for occurrence 1 (GR3 a) and advanced for each occurrence up to
/// <see cref="Occurrence"/> (GR3 b), so a BY phrase that reads a counter yields the value a walk of the whole table gives the occurrence, and a
/// function either phrase activates is activated as often. <see cref="Var"/> counts those occurrences, by its identity (the backend names it);
/// <see cref="Establishes"/> are the default values that read a counter and depend on no repetition below (as <see cref="ValidateLoop.Establishes"/>).
/// Outermost table first: an inner pinned table is a step of the outer one's <see cref="Body"/>.</summary>
public sealed record ValidatePinned(MethodLocal Var, Position Occurrence, IReadOnlyList<ValidateCounter> Counters,
    IReadOnlyList<ValidateDefault> Establishes, IReadOnlyList<ValidateStep> Body) : ValidateStep
{
    /// <inheritdoc/>
    public override IEnumerable<ValidateElement> Elements() => Body.SelectMany(s => s.Elements());

    /// <inheritdoc/>
    public override IEnumerable<ValidatePresent> PresentSubjects() => Body.SelectMany(s => s.PresentSubjects());

    /// <inheritdoc/>
    public override IEnumerable<ValidateLoop> Loops() => Body.SelectMany(s => s.Loops());

    /// <inheritdoc/>
    public override IEnumerable<ValidateDefault> OccurrenceDefaults() => [.. Establishes, .. Body.SelectMany(s => s.OccurrenceDefaults())];
}

/// <summary>A group of the operand that is an element of its own (<see cref="Group"/>: its entry wrote a DESTINATION clause, a CLASS clause or
/// content-validation entries) with the steps of its subordinates (<see cref="Members"/>), in definition order. The tree is kept because the stages
/// order a group differently against its subordinates: stages one and two take the elements in definition order, the group first, while stage three
/// checks "the subordinate data item ... before content validation on the group item" (§2002:14.8.46.3 GR6c) and stage four the same for relation
/// validation (GR6d). A group with no stage of its own is no step: its subordinates' steps stand in its place.</summary>
public sealed record ValidateGroup(ValidateElement Group, IReadOnlyList<ValidateStep> Members) : ValidateStep
{
    /// <inheritdoc/>
    public override IEnumerable<ValidateElement> Elements() => [Group, .. Members.SelectMany(s => s.Elements())];

    /// <inheritdoc/>
    public override IEnumerable<ValidatePresent> PresentSubjects() => Members.SelectMany(s => s.PresentSubjects());

    /// <inheritdoc/>
    public override IEnumerable<ValidateLoop> Loops() => Members.SelectMany(s => s.Loops());

    /// <inheritdoc/>
    public override IEnumerable<ValidateDefault> OccurrenceDefaults() => Members.SelectMany(s => s.OccurrenceDefaults());
}

/// <summary>An element of the operand whose entry wrote a PRESENT WHEN clause, format 2 (§2002:13.16.39; §2023:13.18.41), with the steps of the element
/// and its subordinates (<see cref="Body"/>, which may be empty when none of them has a check). <see cref="Present"/> is condition-2, "evaluated at the
/// beginning of the execution of the format validation stage" (§2023:13.18.41.4 GR5), once per occurrence: where it is true the subject is processed
/// at every stage (GR5 a); where it is false "the data item that is the subject of the entry and all data items subordinate to it are not processed at
/// this and all subsequent stages" (GR5 b). A REDEFINES view is an element like any other (§2002:13.16.42.3 GR3), so PRESENT WHEN is what selects
/// among the views of one storage. The emitter evaluates <see cref="Present"/> in stage one and every later stage reads that answer: a later stage
/// may have changed what the condition reads (stage two's moves), and a function it activates is activated once (§2023:8.4.3.2.4 GR1).</summary>
public sealed record ValidatePresent(BoundCondition Present, IReadOnlyList<ValidateStep> Body) : ValidateStep
{
    /// <inheritdoc/>
    public override IEnumerable<ValidateElement> Elements() => Body.SelectMany(s => s.Elements());

    /// <inheritdoc/>
    public override IEnumerable<ValidatePresent> PresentSubjects() => [this, .. Body.SelectMany(s => s.PresentSubjects())];

    /// <inheritdoc/>
    public override IEnumerable<ValidateLoop> Loops() => Body.SelectMany(s => s.Loops());

    /// <inheritdoc/>
    public override IEnumerable<ValidateDefault> OccurrenceDefaults() => Body.SelectMany(s => s.OccurrenceDefaults());
}

/// <summary>The establishment by stage one, at the element's place in definition order, of a default value held once whose DEFAULT identifier reads an
/// earlier element's default that depends on the occurrence (<see cref="ValidateLoop.Establishes"/>): <see cref="Default"/> is filled after the stage has
/// established that one, where the statement's other defaults are filled ahead of stage one (<see cref="BoundValidate.Defaults"/>). No other stage does
/// anything here.</summary>
public sealed record ValidateEstablish(ValidateDefault Default) : ValidateStep
{
    /// <inheritdoc/>
    public override IEnumerable<ValidateElement> Elements() => [];

    /// <inheritdoc/>
    public override IEnumerable<ValidatePresent> PresentSubjects() => [];

    /// <inheritdoc/>
    public override IEnumerable<ValidateLoop> Loops() => [];

    /// <inheritdoc/>
    public override IEnumerable<ValidateDefault> OccurrenceDefaults() => [Default];
}

/// <summary>An element of the operand that the FOR phrase of a VALIDATE-STATUS clause names (§2023:13.18.62; <see cref="Target"/>), with the steps of
/// the element and its subordinates (<see cref="Body"/>), at the occurrence <see cref="Occurrence"/> names (one position per table the element lies in,
/// outermost first). Stage one reaching it is what makes the occurrence processed: an element a false PRESENT WHEN condition or a DEPENDING count
/// leaves out keeps "a unique value signifying not processed" (§2023:14.9.50.4 GR5), which the clause reads as neither valid nor invalid
/// (§2023:13.18.62.4 GR7). Every element of <see cref="Body"/> that a stage finds invalid adds its kind to the target's indicator at this occurrence
/// too: "A group data item is considered invalid on format if it has a subordinate item that is invalid on format", and invalid on content or relation
/// "if it has a subordinate item that is invalid for that reason, or if the group item's own internal indicator shows that it was rejected at that
/// stage" (GR6 e).</summary>
public sealed record ValidateStatusMark(ValidateStatusTarget Target, IReadOnlyList<Position> Occurrence, IReadOnlyList<ValidateStep> Body) : ValidateStep
{
    /// <inheritdoc/>
    public override IEnumerable<ValidateElement> Elements() => Body.SelectMany(s => s.Elements());

    /// <inheritdoc/>
    public override IEnumerable<ValidatePresent> PresentSubjects() => Body.SelectMany(s => s.PresentSubjects());

    /// <inheritdoc/>
    public override IEnumerable<ValidateLoop> Loops() => Body.SelectMany(s => s.Loops());

    /// <inheritdoc/>
    public override IEnumerable<ValidateDefault> OccurrenceDefaults() => Body.SelectMany(s => s.OccurrenceDefaults());
}

/// <summary>One data item a VALIDATE-STATUS clause's FOR phrase names within the operand (identifier-2, §2023:13.18.62.2), at <see cref="Item"/>'s
/// first occurrence, for its description: the emitter keeps one internal indicator for each of its occurrences that the statement reaches
/// (<see cref="ValidateStatusMark"/>). <see cref="Pinned"/> are the occurrence numbers identifier-1's own subscripts pin, for the tables above or at
/// identifier-1 (empty when identifier-1 is no table element): an occurrence of the item whose numbers differ there is no element of the operand, so
/// a clause naming it is not "referenced directly or indirectly as the operand" of this statement (GR6). One instance per item and statement: the
/// clauses that name it read the one indicator.</summary>
public sealed record ValidateStatusTarget(Place Item, IReadOnlyList<Position> Pinned);

/// <summary>Stage five's update of one data description entry that contains VALIDATE-STATUS clauses (§2023:13.18.62.4): for each occurrence of the
/// subject (GR8; one <see cref="ValidateStatusDimension"/> per table the subject lies in, outermost first, none when it lies in none), the
/// <see cref="Clauses"/> in the order written until one takes effect (GR5), and where none does but a clause names an element of the operand at that
/// occurrence, <see cref="Initialize"/>, "an implicit INITIALIZE statement without the VALUE or REPLACING phrases" (GR6, GR7). A clause whose
/// identifier-2 names no element of the operand at that occurrence leaves the subject unchanged (GR6: "otherwise, the data item remains unchanged").</summary>
public sealed record ValidateStatusEntry(IReadOnlyList<ValidateStatusDimension> Occurrences, IReadOnlyList<ValidateStatusClause> Clauses,
    BoundInitialize Initialize);

/// <summary>One table the subject of a VALIDATE-STATUS entry lies in: <see cref="Var"/> its occurrence number by its identity (the backend names it),
/// from 1 through <see cref="Occurs"/>, the fixed number of occurrences its OCCURS clause specifies (§2023:13.18.62.3 SR3: no DEPENDING phrase).</summary>
public sealed record ValidateStatusDimension(MethodLocal Var, int Occurs);

/// <summary>One VALIDATE-STATUS clause as stage five applies it (§2023:13.18.62.4): <see cref="Error"/> true for the ERROR phrase, false for NO ERROR;
/// <see cref="On"/> the stages its ON phrase names (<see cref="ValidateStatusStages.None"/> when the phrase is absent, GR2 a, GR3 a); <see cref="For"/>
/// each identifier-2 that names an element of the operand, at the occurrence that corresponds to the subject's (GR8); <see cref="Move"/> literal-1 or
/// identifier-1 moved to the subject at that occurrence when the clause takes effect (GR4), after <see cref="Reads"/>, the steps that identify
/// identifier-1 (a subscript computed into a temporary, the value a reference to an element of the operand reads, §2023:13.18.17.4 GR1).</summary>
public sealed record ValidateStatusClause(bool Error, ValidateStatusStages On, IReadOnlyList<ValidateStatusRead> For, IReadOnlyList<BoundStatement> Reads,
    BoundMove Move);

/// <summary>The indicator of <see cref="Target"/> one clause reads: at the occurrence <see cref="Occurrence"/> names, the literal subscripts of
/// identifier-2 (§2023:13.18.62.3 SR7 a) or the subject's own occurrence numbers (SR7 b), outermost first; empty when the item lies in no table.</summary>
public sealed record ValidateStatusRead(ValidateStatusTarget Target, IReadOnlyList<Position> Occurrence);

/// <summary>The stages of validation the ON phrase of a VALIDATE-STATUS clause names (§2023:13.18.62.2: "one or more" of FORMAT, CONTENT and RELATION,
/// each at most once). Each value is the bit of the internal indicator's kind of invalidity (§2023:14.9.50.4 GR5), so a clause asks its stages with
/// one mask.</summary>
[Flags]
public enum ValidateStatusStages
{
    /// <summary>No ON phrase: the clause asks whether the indicator is still at its initial valid value.</summary>
    None = 0,

    /// <summary>"invalid on format".</summary>
    Format = 1,

    /// <summary>"invalid on content".</summary>
    Content = 2,

    /// <summary>"invalid on relation".</summary>
    Relation = 4,
}
