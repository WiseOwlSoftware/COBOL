// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

/// <summary>The kinds of per-position predicate a §15.x.3 argument rule states beyond the operand's class
/// (more than the class column can carry). The per-position predicates are the members here;
/// the rules about the argument list as a whole are <see cref="CrossArgRule"/>.</summary>
public enum ArgPredicateKind
{
    /// <summary>"shall be at least N character positions in length" (§2023:15.57.3 AR1 / §2023:15.97.3 AR1 / §2023:15.78.3 AR1's
    /// second half). Decided only where the operand's width is static (a literal, a fixed item, a literal-length
    /// reference modification); an operand whose width only the run knows is asked there, by the one run-time length test
    /// (<c>IntrinsicArguments.LengthViolation</c>).</summary>
    MinWidth,
    /// <summary>"shall be [exactly] N character position(s) in length" (§2023:15.70.3 AR1's "one character position",
    /// §2023:15.96.3 AR2's "a single character"). Same static-width discipline as <see cref="MinWidth"/>.</summary>
    ExactWidth,
    /// <summary>"data items or literals" (§2023:15.18.3 AR1) and "data item or literal" (§2023:15.12.3 AR1's argument-1): the shape
    /// half, which <see cref="IntegerDataItemOrLiteralOnly"/> shares for the integer positions. Narrower than §2023:15.3 type 6:
    /// an arithmetic expression (a parenthesized item or literal included) is barred outright, whatever it
    /// evaluates to; a nested function-identifier is a
    /// data item (<see cref="IntrinsicArgumentRules.IsDataItem"/>) and its integer-ness is the class
    /// kind's test.</summary>
    DataItemOrLiteralOnly,
    /// <summary>"shall be an integer data item or integer literal" (§2023:15.37.3 AR3) and "numeric integer literals or data
    /// items" (§2023:15.12.3 AR1's bases): the shape half of <see cref="DataItemOrLiteralOnly"/>, and the form of the literal. An
    /// integer literal "is a fixed-point numeric literal that contains no decimal point" (§2023:8.3.3.3.2), so <c>2.0</c> is
    /// refused although its value is integral, the one half of "integer literal" the class kind's value test (§2023:15.3 type 6)
    /// cannot see. A literal whose value is not integral (<c>2.5</c>) or that is floating-point is the class kind's to refuse,
    /// so each violation is reported once.</summary>
    IntegerDataItemOrLiteralOnly,
    /// <summary>"shall be a data item" with no literal alternative (§2023:15.48.3 AR3: INTEGER-OF-FORMATTED-DATE's
    /// argument-2; §2023:15.96.3 AR1: TRIM's argument-1). The one question is <see cref="IntrinsicArgumentRules.IsDataItem"/>: a literal, a figurative
    /// constant, a boolean expression or an arithmetic expression is not one; a data reference, a counter register
    /// and a function-identifier (§2023:8.4.3.2.4 GR1: "a temporary data item") are.</summary>
    DataItemOnly,
    /// <summary>"nor shall it be a strongly-typed group item" (§2023:15.59.3 AR1 / §2023:15.63.3 AR1 / §2023:15.71.3 AR1 /
    /// §2023:15.72.3 AR1): a group whose TYPE is STRONG (<c>StrongTypeModel.IsStrongGroup</c>); §2023:15.3 AR2 treats
    /// every OTHER strongly-typed group as an alphanumeric argument, which is why this cannot be a class.</summary>
    NotStrongGroup,
    /// <summary>"shall be of category alphanumeric or national" (§2023:15.68.3 AR1 and, through §2023:15.94.3 AR1,
    /// TEST-NUMVAL-C; §2023:15.67.3 AR1 / §2023:15.69.3 AR1 say "an alphanumeric or national … data item", which §2023:8.5.2.1's
    /// closing sentence and §2023:8.5.2.3 GR4 / §2023:8.5.2.10 GR4, "Such an item is referred to as an alphanumeric [a
    /// national] data item", each item listed being of that category, read as the category), the
    /// finer axis under the position's class kind. Table 2 puts the edited categories
    /// (numeric-edited, alphanumeric-edited, national-edited) in class alphanumeric or national, so the class kind
    /// admits them; a category-worded rule does not. Declared per position beside the class kind, never as a
    /// second kind: the class set is the same for the category-worded and the class-worded rows (TEST-NUMVAL's
    /// "a data item of class alphanumeric or national", §2023:15.93.3 AR1), and only this predicate tells them apart.</summary>
    CharacterCategory,
}
