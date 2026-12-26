// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>The extreme values ONE data description permits, rendered as decimal literal TEXT: the exact value of a fixed-point
/// or numeric-edited description, and the shortest decimal that identifies the value of a binary floating-point one, which a consumer
/// that evaluates it reads through <see cref="AlgebraicRanges.BinaryCarrierOf"/>.</summary>
/// <param name="Farthest">The POSITIVE algebraic value of greatest finite magnitude the description permits —
/// ISO §2023:15.43.4 RV2 ("the positive algebraic value of greatest finite magnitude that may be represented in
/// argument-1") and §2023:14.9.39.4 GR32a ("the value farthest away from zero permitted by the specifications of
/// identifier-14") name the same quantity.</param>
/// <param name="FarthestNegative">The NEGATIVE value of greatest finite magnitude, or <c>null</c> when the
/// description cannot represent a sign at all. ⚠ It is NOT always <c>-Farthest</c>: a two's-complement container
/// reaches one further down (<c>PIC S9(4) COMP-5</c> spans −32768..32767 — DOC-A.1-208; BINARY-SHORT likewise,
/// §2023:13.18.60.4 GR12 / DOC-A.1-206), which is exactly the asymmetry §2023:14.9.39.3 SR31a makes the SIGN phrase
/// mandatory for.</param>
/// <param name="Nearest">The nonzero value NEAREST to zero the description permits — §2023:15.83.4 RV2's "smallest
/// algebraic value that may represent the difference between two values represented in argument-1" and
/// §2023:14.9.39.4 GR36a's "the nonzero value nearest to zero permitted by the specifications of identifier-14".
/// Always a POSITIVE magnitude; a caller wanting the negative one prefixes the sign. <c>null</c> for a
/// FLOATING-POINT numeric-edited picture, and deliberately so: no rule in the standard asks for it (§2023:15.83.3 AR1
/// admits category numeric ONLY, and §2023:14.9.39.3 SR31 likewise), so deriving one here would be a lookup nothing
/// reads and therefore nothing has ever contradicted (feedback_a_dead_lookup_is_also_unverified). A future
/// caller derives it from §2023:13.18.40.4 GR13's significand normalization, which is the part this would have to
/// guess at.</param>
/// <param name="Zero">Zero rendered AT THIS DESCRIPTION'S OWN SCALE — <c>"0.00"</c> for a <c>9V99</c> item, not
/// <c>"0"</c>. It rides here rather than being recomputed by callers because the scale that produces it is an
/// EDITED mask's fractional width, which is not <c>PicInfo.Scale</c>; §2023:15.58.4's lowest value for an item that
/// cannot represent a sign IS this, and a literal at the wrong scale then feeds whatever arithmetic reads it.</param>
internal readonly record struct AlgebraicRange(string Farthest, string? FarthestNegative, string? Nearest, string Zero);
