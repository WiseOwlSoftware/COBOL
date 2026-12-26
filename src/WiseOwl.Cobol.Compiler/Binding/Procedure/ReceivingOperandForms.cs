// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using System.Collections.Frozen;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure;

using Core = CobolParserCore;

/// <summary>An identifier FORM that ISO §2023:8.4.3 forbids as a receiving operand, each by a syntax rule written into the
/// format itself rather than into any statement. The receiving chokepoint
/// (<see cref="ReceivingOperandBinder.ResolveReceiving(Core.DataReferenceContext)"/> and its <c>receivingIdentifier</c>
/// overloads) classifies a receiver into one of these BEFORE it is resolved, and <see cref="ReceivingOperandForms"/>
/// holds the one row per form that names its rule — so a form cannot be added without deciding its receiving rule
/// (<c>ReceivingOperandFormDriftTests</c>).
/// <para>The two COMPUTED formats are not members: a function-identifier (§2023:8.4.3.2.3 SR1) and an inline method
/// invocation (§2023:8.4.3.4.3 SR1) are excluded from every purely receiving grammar rule structurally
/// (<c>InlineMethodInvocationOperandDriftTests</c>), and the mixed arithmetic rules name them
/// (<c>ArithmeticOperandRole</c>). A constant-name is not a member either: it is a literal (§2023:13.10.4 GR1), not an
/// identifier format, and only its resolution tells it from a data-name.</para></summary>
internal enum NonReceivableForm
{
    /// <summary>§2023:8.4.3.5.3 SR2 — an object-view (<c>identifier-1 AS …</c>), including a view of SELF, SUPER or NULL.</summary>
    ObjectView,
    /// <summary>§2023:8.4.3.6.3 SR1 — the predefined object reference EXCEPTION-OBJECT.</summary>
    ExceptionObject,
    /// <summary>§2023:8.4.3.7.3 SR1 — the predefined object reference (or predefined address) NULL.</summary>
    Null,
    /// <summary>§2023:8.4.3.8.3 SR2 — SELF.</summary>
    Self,
    /// <summary>§2023:8.4.3.8.3 SR2 — SUPER.</summary>
    Super,
    /// <summary>§2023:8.4.3.11.3 SR5 — a data-address-identifier (<c>ADDRESS OF identifier-1</c>).</summary>
    DataAddress,
    /// <summary>§2023:8.4.3.12.3 SR3 — a function-address-identifier (<c>ADDRESS OF FUNCTION …</c>).</summary>
    FunctionAddress,
    /// <summary>§2023:8.4.3.13.3 SR4 — a program-address-identifier (<c>ADDRESS OF PROGRAM …</c>).</summary>
    ProgramAddress,
    /// <summary>§2023:8.4.3.14.3 SR2 — LINAGE-COUNTER.</summary>
    LinageCounter,
    /// <summary>§2023:8.4.3.15.3 SR3 — LINE-COUNTER.</summary>
    LineCounter,
}

/// <summary>⛔ THE ONE TABLE OF RECEIVING-OPERAND PROHIBITIONS BY IDENTIFIER FORM. Before it, the
/// rules lived in three places that disagreed: the receiving chokepoint named EXCEPTION-OBJECT, LINAGE-COUNTER and
/// LINE-COUNTER; SET Format 5 and INVOKE RETURNING named the object-view (each with its own message); and NULL, SELF,
/// SUPER and the address-identifiers reached no rule at all — a receiving slot that took only a data reference refused
/// them as a parse error re-coded to §2023:8.9 (COBOL0901 "'SELF' is a reserved word … cannot be used as a user-defined
/// word"), a rule the program had not broken. Every row is asked by <see cref="ReceivingOperandBinder"/>'s receiving
/// chokepoint and by nothing else.</summary>
internal static class ReceivingOperandForms
{
    /// <summary>One form's prohibition: the descriptor it reports under and the message it reports, given the operand as
    /// written.</summary>
    internal readonly record struct Rule(DiagnosticDescriptor Descriptor, Func<string, EditionInfo, string> Message);

    /// <summary>Every <see cref="NonReceivableForm"/>, with the rule that forbids it. Each message quotes or names its own
    /// clause (cite.py --check: §2023:8.4.3.5.3 SR2, §2023:8.4.3.6.3 SR1, §2023:8.4.3.7.3 SR1, §2023:8.4.3.8.3 SR2, §2023:8.4.3.11.3 SR5,
    /// §2023:8.4.3.12.3 SR3, §2023:8.4.3.13.3 SR4, §2023:8.4.3.14.3 SR2, §2023:8.4.3.15.3 SR3 — all OK), at the edition in force: an
    /// address-identifier's rule is §2002:8.4.2.11.2 SR5 and §2002:8.4.2.12.2 SR4 at COBOL-2002, §2014:8.4.2.11.2 SR6, §2014:8.4.2.12.2
    /// SR3 and §2014:8.4.2.13.2 SR4 at COBOL-2014 (kb/Work PB7672).</summary>
    internal static readonly FrozenDictionary<NonReceivableForm, Rule> Rules = new Dictionary<NonReceivableForm, Rule>
    {
        [NonReceivableForm.ObjectView] = new(DiagnosticCatalog.ObjectViewReceiving, (w, _) =>
            $"'{w}' is written as a receiving operand: an object-view shall not be specified as a receiving operand "
            + "(ISO §2023:8.4.3.5.3 SR2)"),
        [NonReceivableForm.ExceptionObject] = new(DiagnosticCatalog.ExceptionObjectReceiving, (_, _) =>
            "EXCEPTION-OBJECT shall not be specified as a receiving operand (ISO §2023:8.4.3.6.3 SR1) — it is the "
            + "predefined object reference for the CURRENT exception object (§2023:8.4.3.6.4 GR1), set by the run unit when "
            + "an exception is raised"),
        [NonReceivableForm.Null] = new(DiagnosticCatalog.NullReceiving, (w, _) =>
            $"'{w}' is written as a receiving operand: NULL shall not be specified as a receiving operand (ISO "
            + "§2023:8.4.3.7.3 SR1); write the item that is to receive NULL as the receiver (SET item TO NULL)"),
        [NonReceivableForm.Self] = new(DiagnosticCatalog.SelfSuperReceiving, (w, ed) =>
            $"'{w}' is written as a receiving operand: SELF is an identifier format that shall not be specified as a "
            + $"receiving operand ({ed.CiteRule("§2023:8.4.3.8.3 SR2", "§2023:8.4.3.8.3 SR2", y2002: "§2002:8.4.2.8.2 SR2", y2014: "§2014:8.4.2.8.2 SR2")})"),
        [NonReceivableForm.Super] = new(DiagnosticCatalog.SelfSuperReceiving, (w, ed) =>
            $"'{w}' is written as a receiving operand: SUPER is an identifier format that shall not be specified as a "
            + $"receiving operand ({ed.CiteRule("§2023:8.4.3.8.3 SR2", "§2023:8.4.3.8.3 SR2", y2002: "§2002:8.4.2.8.2 SR2", y2014: "§2014:8.4.2.8.2 SR2")})"),
        [NonReceivableForm.DataAddress] = new(DiagnosticCatalog.AddressIdentifierReceiving, (w, ed) =>
            $"'{w}' is written as a receiving operand: a data-address-identifier shall not be specified as a receiving operand ("
            + ed.CiteRuleFrom2002("§2002:8.4.2.11.2 SR5", "§2023:8.4.3.11.3 SR5", y2014: "§2014:8.4.2.11.2 SR6")
            + "); only the SET statement's data-pointer-assignment receiver ADDRESS OF data-name-1 stores an address ("
            + ed.CiteFrom2002("§2002:14.8.35.1", "§2023:14.9.39.2", y2014: "§2014:14.9.35.1") + ")"),
        [NonReceivableForm.FunctionAddress] = new(DiagnosticCatalog.AddressIdentifierReceiving, (w, ed) =>
            $"'{w}' is written as a receiving operand: a function-address-identifier shall not be specified as a "
            + $"receiving operand ({ed.CiteRuleFrom2014("§2014:8.4.2.12.2 SR3", "§2023:8.4.3.12.3 SR3")})"),
        [NonReceivableForm.ProgramAddress] = new(DiagnosticCatalog.AddressIdentifierReceiving, (w, ed) =>
            $"'{w}' is written as a receiving operand: a program-address-identifier shall not be specified as a "
            + $"receiving operand ({ed.CiteRuleFrom2002("§2002:8.4.2.12.2 SR4", "§2023:8.4.3.13.3 SR4", y2014: "§2014:8.4.2.13.2 SR4")})"),
        [NonReceivableForm.LinageCounter] = new(DiagnosticCatalog.LinageCounterReceiving, (_, edition) =>
            "LINAGE-COUNTER shall not be referenced as a receiving operand ("
            + edition.CiteRule("§1985:VII.1.3.7", "§2023:8.4.3.14.3 SR2", y2002: "§2002:8.4.2.13.2 SR2", y2014: "§2014:8.4.2.14.2 SR2") + "); only the "
            + "input-output control system may change its value ("
            + edition.CiteRule("§1985:VII.1.3.7", "§2023:13.18.34.4 GR7b", y2002: "§2002:13.16.32.3 GR7b", y2014: "§2014:13.18.34.3 GR7b") + ")"),
        [NonReceivableForm.LineCounter] = new(DiagnosticCatalog.ReportLineCounterReceiving, (_, edition) =>
            "LINE-COUNTER shall not be referenced as a receiving operand ("
            + edition.CiteRuleByChain("§2023:8.4.3.15.3 SR3", y2002: "§2002:8.4.2.14.2 SR3", y2014: "§2014:8.4.2.15.2 SR3") + ")"),
    }.ToFrozenDictionary();

    /// <summary>The form of a <c>nonReceivableIdentifier</c> — the grammar's superset of the formats above that a
    /// receiving position writes. A view of SELF, SUPER or NULL is an object-view (the format written), so the view is
    /// asked first.</summary>
    internal static NonReceivableForm FormOf(Core.NonReceivableIdentifierContext n) =>
        n.objectViewPhrase().Length != 0 ? NonReceivableForm.ObjectView
        : n.selfAndSuper() is { } ss ? (ss.SELF() is not null ? NonReceivableForm.Self : NonReceivableForm.Super)
        : n.predefinedNull() is not null ? NonReceivableForm.Null
        : n.functionAddressIdentifier() is not null ? NonReceivableForm.FunctionAddress
        : NonReceivableForm.ProgramAddress;

    /// <summary>The form of a <c>sendingIdentifier</c> whose statement makes it a receiving operand (INSPECT's identifier-1 with
    /// REPLACING or CONVERTING), or null for a data reference, which the resolved receiver's own prohibitions judge, and for the two
    /// computed formats (see <see cref="NonReceivableForm"/>).</summary>
    internal static NonReceivableForm? FormOf(Core.SendingIdentifierContext s) =>
        s.addressIdentifier() is { } address
            ? address.programAddressIdentifier() is not null ? NonReceivableForm.ProgramAddress
                : address.functionAddressIdentifier() is not null ? NonReceivableForm.FunctionAddress : NonReceivableForm.DataAddress
            : FormOfOoIdentifier(s.objectView() ?? (Antlr4.Runtime.ParserRuleContext?)s.selfAndSuper());

    /// <summary>The form of an OO identifier written as the sole primary of an expression (<c>SoleOperand.OoIdentifier</c>)
    /// where the position makes it a receiving operand without a receiving grammar slot — CALL Format 1's keyword-less
    /// identifier-2 under the prevailing BY REFERENCE (§2023:14.9.4.3 SR5 "specified or implied"). Null for an inline method
    /// invocation, a computed format whose exclusion is not a row here (see <see cref="NonReceivableForm"/>).</summary>
    internal static NonReceivableForm? FormOfOoIdentifier(Antlr4.Runtime.ParserRuleContext? ooIdentifier) => ooIdentifier switch
    {
        Core.ObjectViewContext => NonReceivableForm.ObjectView,
        Core.SelfAndSuperContext ss => ss.SELF() is not null ? NonReceivableForm.Self : NonReceivableForm.Super,
        _ => null,
    };
}
