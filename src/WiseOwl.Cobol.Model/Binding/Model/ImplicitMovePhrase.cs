// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>The phrase whose own rules make a move (the <c>… FROM</c> of RELEASE / WRITE / REWRITE and the
/// <c>… INTO</c> of READ / RETURN) named so that every consumer of the resulting <c>BoundMove</c> (the
/// MOVE binder's syntax screens, <c>VersionConformancePass.GateMove</c>, and any rule written tomorrow) reports
/// the statement the programmer actually wrote instead of a MOVE they never typed.
/// <para><paramref name="Cite"/> is the clause that imports the MOVE statement's rules into the phrase: ISO
/// §2023:14.9.32.4 GR4a for RELEASE, §2023:14.9.51.4 GR5a for WRITE, §2023:14.9.30.4 GR4b for READ INTO, and so on. It is
/// carried, not re-derived, because the diagnostic has to name the rule that made the phrase a MOVE.</para>
/// <para><see cref="Cite2002"/> and <see cref="Cite2014"/> are that clause in the 2002 and the 2014 text. One may be left
/// null only where the message record's automatic rewrite (<see cref="EditionInfo.CitingInForce"/>) gives the counterpart of
/// <paramref name="Cite"/>, which is always the 2023 clause.</para></summary>
public sealed record ImplicitMovePhrase(string Statement, string Cite)
{
    /// <summary>The COBOL-2002 clause; null where <see cref="Cite"/> serves (see the type's remarks).</summary>
    public string? Cite2002 { get; init; }

    /// <summary>The COBOL-2014 clause; null where <see cref="Cite"/> serves (see the type's remarks).</summary>
    public string? Cite2014 { get; init; }

    /// <summary>The clause that imports the MOVE rules, in the edition in force.</summary>
    public string CiteIn(EditionInfo edition) => edition.Cite(Cite, Cite, y2002: Cite2002, y2014: Cite2014);

    /// <summary>True when the owning statement's own rule asks the §2023:14.9.25.3 validity question for this move, in
    /// its own framing, so <c>MoveBinder.BindMoveOf</c> must not ask it again per receiver. Two statements:
    /// INITIALIZE, §2023:14.9.20.3 SR4 asks it once per REPLACING category (a hypothetical MOVE into "an item of the
    /// specified category"), and the §2023:14.9.20.4 GR6a/GR6c senders are valid by construction, and ACCEPT format 2,
    /// whose §2023:14.9.1.3 SR3 names the refused receiver classes itself. The move is still bound
    /// (frozen, classified and storage-marked) which a move built in the emitter would skip.</summary>
    public bool ValidityAskedByStatement { get; init; }

    /// <summary>True when the owning statement identifies the receiving operand before it evaluates the sending one,
    /// so the move's store keeps that order instead of the MOVE statement's sender-first order (§2023:14.9.25.4 GR1,
    /// <c>PlaceIdentification.SenderFirst</c>). INITIALIZE is the one such statement: its rules give
    /// no timing of their own, so §2023:14.6.4 GR7 applies ("the identifiers within a statement are evaluated in left to
    /// right order as the first operation of the execution of that statement") and identifier-1, the receiver, is
    /// written before the REPLACING phrase's sending identifier.</summary>
    public bool ReceiverIdentifiedFirst { get; init; }

    /// <summary>INITIALIZE's implicit elementary MOVE: ISO §2023:14.9.20.4 GR4, "Otherwise, the implicit statement is:
    /// MOVE sending-operand TO receiving-operand."</summary>
    public static readonly ImplicitMovePhrase Initialize =
        new("INITIALIZE", "ISO §2023:14.9.20.4 GR4")
        {
            Cite2002 = "ISO §2002:14.8.19.3 GR4", Cite2014 = "ISO §2014:14.9.19.3 GR4",
            ValidityAskedByStatement = true, ReceiverIdentifiedFirst = true,
        };

    /// <summary>MOVE CORRESPONDING's per-pair move: ISO §2023:14.9.25.4 GR11, "The results are the same as if the user
    /// had referred to each pair of corresponding identifiers in separate MOVE statements." The pair was selected
    /// by §2023:14.7.6 GR2's own MOVE-validity filter, so the screens pass by construction and are asked anyway.</summary>
    public static readonly ImplicitMovePhrase MoveCorresponding =
        new("MOVE CORRESPONDING", "ISO §2023:14.9.25.4 GR11")
        { Cite2002 = "ISO §2002:14.8.24.3 GR6", Cite2014 = "ISO §2014:14.9.24.3 GR11" };

    /// <summary>GOBACK RETURNING's move into the procedure-division RETURNING item: an implementor extension to
    /// §2023:14.9.18 (the ISO general format has no RETURNING phrase); ISO §2023:14.9.18.4 GR2 makes that item's value "the
    /// result of the program activation", and the extension fills it by the MOVE rules.</summary>
    public static readonly ImplicitMovePhrase GobackReturning =
        new("GOBACK RETURNING", "ISO §2023:14.9.18.4 GR2 (implementor extension)")
        {
            Cite2002 = "ISO §2002:14.8.13.3 GR6, through §2002:14.8.17.3 GR1 (implementor extension)",
            Cite2014 = "ISO §2014:14.9.13.3 GR6, through §2014:14.9.17.3 GR1 (implementor extension)",
        };

    /// <summary>The DEFAULT clause's establishment of a default value at the VALIDATE statement's stage one: §2023:13.18.17.3 SR2,
    /// "Literal-1 or the data item referenced by identifier-1 shall be valid as a sending operand for a MOVE statement specifying the subject of
    /// the entry as the receiving operand". The validity is asked once per entry (<c>ValidationClauseScreen.ScreenClauses</c>), so the move each VALIDATE
    /// binds takes <see cref="ValidityAskedByStatement"/>.</summary>
    public static readonly ImplicitMovePhrase ValidateDefault =
        new("a DEFAULT clause", "ISO §2023:13.18.17.3 SR2") { Cite2002 = "ISO §2002:13.16.16.2 SR2", Cite2014 = "ISO §2014:13.18.17.2 SR2" };

    /// <summary>The DESTINATION clause's implicit MOVE at the VALIDATE statement's stage two: §2023:13.18.18.3 SR1, "a
    /// syntactically correct MOVE statement results when that data item is the receiving operand and the subject of the entry … is the sending
    /// operand", and §2002:13.16.17.3 GR6, the move "according to the rules for the MOVE statement". Screened once per entry, as
    /// <see cref="ValidateDefault"/>.</summary>
    public static readonly ImplicitMovePhrase ValidateDestination =
        new("a DESTINATION clause", "ISO §2023:13.18.18.3 SR1") { Cite2002 = "ISO §2002:13.16.17.2 SR1", Cite2014 = "ISO §2014:13.18.18.2 SR1" };

    /// <summary>The VALIDATE statement's hold of an occurs-depending table's number of occurrences: §2023:14.9.50.4 GR7 c, the value of the data item
    /// the DEPENDING phrase references "is evaluated as soon as the clause is encountered during the format validation stage" and "establishes, for
    /// this and all subsequent stages of processing of the current VALIDATE statement, the number of occurrences". The receiver is a temporary of the
    /// DEPENDING item's own description, so the move copies the value exactly and asks no validity question.</summary>
    public static readonly ImplicitMovePhrase ValidateOccurrenceCount =
        new("the evaluation of an OCCURS clause's DEPENDING phrase", "§2023:14.9.50.4 GR7c")
        { Cite2002 = "§2002:14.8.46.3 GR7c", Cite2014 = "§2014:14.9.46.3 GR7c" };

    /// <summary>The VALIDATE-STATUS clause's implicit MOVE at the VALIDATE statement's stage five: §2023:13.18.62.3 SR1, "Literal-1 or the data item
    /// referenced by identifier-1 shall be valid as a sending operand for a MOVE statement specifying the subject of the entry as the receiving operand",
    /// and §2002:13.16.60.3 GR4, "an implicit MOVE statement in which literal-1 or the current content of the data item referenced by identifier-1 is the
    /// sending operand". Screened once per entry, as <see cref="ValidateDefault"/>.</summary>
    public static readonly ImplicitMovePhrase ValidateStatus =
        new("a VALIDATE-STATUS clause", "ISO §2023:13.18.62.3 SR1") { Cite2002 = "ISO §2002:13.16.60.2 SR1", Cite2014 = "ISO §2014:13.18.62.2 SR1" };

    /// <summary>ACCEPT format 2's transfer: ISO §2023:14.9.1.4 GR6, "The ACCEPT statement causes the information
    /// requested to be transferred to the data item specified by identifier-2 according to the rules for the MOVE
    /// statement", the sender being the GR7-GR12 conceptual unsigned integer item of usage display. The statement
    /// asks the validity question itself (<c>AcceptDisplayBinder</c>, framed under §2023:14.9.1.3 SR3 as COBOL0818),
    /// because SR3 is ACCEPT's own rule over the same receiver classes Table 16 refuses.</summary>
    public static readonly ImplicitMovePhrase AcceptTemporal =
        new("ACCEPT FROM DATE/DAY/DAY-OF-WEEK/TIME", "ISO §2023:14.9.1.4 GR6") { ValidityAskedByStatement = true };

    /// <summary>The transfer of an environment or command-line device's value: a device is the implementor's (ISO §2023:12.3.7.3 SR8), and these give a value, not a
    /// record of characters, so the receiver takes it by the rules for the MOVE statement, a numeric or edited one included.</summary>
    public static readonly ImplicitMovePhrase AcceptHostValue =
        new("ACCEPT FROM an environment or command-line device", "ISO §2023:14.9.25.3") { Cite2002 = "ISO §2002:14.8.24.2", Cite2014 = "ISO §2014:14.9.24.2" };

    /// <summary>The store of the occurrence number of an index-name written as an operand into the item that stands for it
    /// (<see cref="RelaxedRules.IndexNameAsOperand"/>): an integer into an integer item, valid by construction.</summary>
    public static readonly ImplicitMovePhrase IndexOccurrence =
        new("an index-name as an operand", "ISO §2023:14.9.25.3 (implementor extension)")
        {
            Cite2002 = "ISO §2002:14.8.24.2 (implementor extension)", Cite2014 = "ISO §2014:14.9.24.2 (implementor extension)",
            ValidityAskedByStatement = true,
        };

    /// <summary>The value of <c>EXIT PROGRAM RETURNING x</c>, moved where GOBACK RETURNING's is (<see cref="GobackReturning"/>).</summary>
    public static readonly ImplicitMovePhrase ExitProgramReturning =
        new("EXIT PROGRAM RETURNING", "ISO §2023:14.9.25.3 (implementor extension)")
        { Cite2002 = "ISO §2002:14.8.24.2 (implementor extension)", Cite2014 = "ISO §2014:14.9.24.2 (implementor extension)" };

    /// <summary>The value of <c>STOP RUN RETURNING x</c>, moved to the exit status by the rules GOBACK RETURNING's has (<see cref="GobackReturning"/>).</summary>
    public static readonly ImplicitMovePhrase StopRunValue =
        new("STOP RUN with a value", "ISO §2023:14.9.25.3 (implementor extension)")
        { Cite2002 = "ISO §2002:14.8.24.2 (implementor extension)", Cite2014 = "ISO §2014:14.9.24.2 (implementor extension)" };

    /// <summary>UNSTRING's store of the examined characters into identifier-4: ISO §2023:14.9.48.4 GR11c, "shall be
    /// moved into the current receiving area according to the rules for the MOVE statement". The
    /// validity question is the statement's own: §2023:14.9.48.3 SR4 names the admissible receivers (and SR10 the
    /// groups), and the sender is the conceptual elementary alphanumeric / national item GR11 c) defines, so the
    /// MOVE screens are not asked a second time.</summary>
    public static readonly ImplicitMovePhrase UnstringInto =
        new("UNSTRING INTO", "ISO §2023:14.9.48.4 GR11c") { ValidityAskedByStatement = true };

    /// <summary>UNSTRING's store of the delimiting characters into identifier-5: ISO §2023:14.9.48.4 GR11d, the same
    /// sentence for the DELIMITER IN phrase; §2023:14.9.48.3 SR2 is the statement's own validity screen for it.</summary>
    public static readonly ImplicitMovePhrase UnstringDelimiterIn =
        new("UNSTRING DELIMITER IN", "ISO §2023:14.9.48.4 GR11d") { ValidityAskedByStatement = true };

    /// <summary>The element moves of a §2023:14.9.25.4 GR9 variable-length group MOVE: ISO §2023:14.6.9.2, "Correspondingly
    /// numbered elements are moved according to the rules of the MOVE statement specified in 14.9.25, MOVE
    /// statement". The element pair is screened like any other MOVE: §2023:14.6.9.2 names the MOVE
    /// statement's rules, and no statement rule asks the pair's validity on its behalf.</summary>
    public static readonly ImplicitMovePhrase TableElement =
        new("a corresponding table element of a variable-length group", "ISO §2023:14.6.9.2")
        { Cite2014 = "ISO §2014:8.5.1.6.3.5.1" };

    /// <summary>How one receiver of this move names itself in a diagnostic. The name is nullable because a
    /// receiver may be FILLER or an unnamed record area.</summary>
    public string Where(EditionInfo edition, string? receiver) =>
        $"the implicit MOVE of {Statement} to {receiver ?? "the receiving item"} ({CiteIn(edition)})";

    /// <summary>The where-string for a move that may or may not be implicit: the explicit MOVE statement's own
    /// shape when <paramref name="phrase"/> is null. One spelling for both, so a screen written for the explicit
    /// statement reports correctly from an implicit phrase without an arm of its own.</summary>
    public static string WhereOf(EditionInfo edition, ImplicitMovePhrase? phrase, string? receiver) =>
        phrase?.Where(edition, receiver) ?? $"MOVE TO {receiver}";

    /// <summary>The trailing clause a MOVE diagnostic adds when its message already names the receiver its own
    /// way: empty for the explicit MOVE statement. The second of this type's two renderings, and both live
    /// here so a screen cannot invent a third spelling of "the programmer did not write MOVE".</summary>
    public static string Via(EditionInfo edition, ImplicitMovePhrase? phrase) =>
        phrase is null ? "" : $" — the implicit MOVE of {phrase.Statement} ({phrase.CiteIn(edition)})";

}
