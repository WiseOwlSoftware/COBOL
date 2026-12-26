// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

using System.Collections.Frozen;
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
    /// <summary>Every <see cref="NonReceivableForm"/>, with the message of the rule that forbids it as a receiving operand, given the
    /// operand as written. Each message quotes or names its own clause (cite.py --check: §2023:8.4.3.5.3 SR2, §2023:8.4.3.6.3 SR1, §2023:8.4.3.7.3 SR1, §2023:8.4.3.8.3 SR2, §2023:8.4.3.11.3 SR5,
    /// §2023:8.4.3.12.3 SR3, §2023:8.4.3.13.3 SR4, §2023:8.4.3.14.3 SR2, §2023:8.4.3.15.3 SR3 — all OK), at the edition in force: an
    /// address-identifier's rule is §2002:8.4.2.11.2 SR5 and §2002:8.4.2.12.2 SR4 at COBOL-2002, §2014:8.4.2.11.2 SR6, §2014:8.4.2.12.2
    /// SR3 and §2014:8.4.2.13.2 SR4 at COBOL-2014 (kb/Work PB7672).</summary>
    internal static readonly FrozenDictionary<NonReceivableForm, Func<string, DiagnosticMessage>> Rules =
        new Dictionary<NonReceivableForm, Func<string, DiagnosticMessage>>
    {
        [NonReceivableForm.ObjectView] = w => DiagnosticArms.ObjectViewReceiving.ObjectViewNotSpecifiedReceivingOperand.With(w),
        [NonReceivableForm.ExceptionObject] = _ => DiagnosticArms.ExceptionObjectReceiving.ExceptionObjectNotSpecifiedReceivingOperand.With(),
        [NonReceivableForm.Null] = w => DiagnosticArms.NullReceiving.NullNotSpecifiedReceivingOperandWrite.With(w),
        [NonReceivableForm.Self] = w => DiagnosticArms.SelfSuperReceiving.SelfIdentifierFormatNotSpecifiedReceiving.With(w),
        [NonReceivableForm.Super] = w => DiagnosticArms.SelfSuperReceiving.SuperIdentifierFormatNotSpecifiedReceiving.With(w),
        [NonReceivableForm.DataAddress] = w => DiagnosticArms.AddressIdentifierReceiving.DataAddressIdentifierNotSpecifiedReceiving.With(w),
        [NonReceivableForm.FunctionAddress] = w => DiagnosticArms.AddressIdentifierReceiving.FunctionAddressIdentifierNotSpecifiedReceiving.With(w),
        [NonReceivableForm.ProgramAddress] = w => DiagnosticArms.AddressIdentifierReceiving.ProgramAddressIdentifierNotSpecifiedReceiving.With(w),
        [NonReceivableForm.LinageCounter] = _ => DiagnosticArms.LinageCounterReceiving.LinageCounterNotReferencedReceivingOperand.With(),
        [NonReceivableForm.LineCounter] = _ => DiagnosticArms.ReportLineCounterReceiving.LineCounterNotReferencedReceivingOperand.With(),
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
