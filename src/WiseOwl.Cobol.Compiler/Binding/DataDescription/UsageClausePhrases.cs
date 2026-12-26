// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.DataDescription;

/// <summary>The optional phrases of one USAGE clause (ISO §2023:13.18.60.2) as the binder admits them: each field holds
/// what the program wrote only when the phrase is legal on the clause's usage, and its default otherwise, so a
/// refused phrase can never go on to change a representation.</summary>
/// <param name="Unsigned">UNSIGNED on a fixed-width binary usage (SIGNED is the default, §2023:13.18.60.4 GR12).</param>
/// <param name="NoSign">WITH NO SIGN on PACKED-DECIMAL (§2023:13.18.60.4 GR11). Its effect and its §2023:13.18.40.3 SR31
/// screen are adjudicated per elementary item in <c>UsageInheritancePass</c>, because §2023:13.18.60.4 GR1 hands a
/// group-level clause, phrase included, to each elementary item in the group.</param>
/// <param name="Endianness">The item's own endianness-phrase (§2023:13.18.60.4 GR19a/b), which wins over the OPTIONS
/// FLOAT-BINARY clause's implied one by §2023:11.9.8.3 SR2/SR3's own wording.</param>
/// <param name="Encoding">The item's own encoding-phrase (§2023:13.18.60.4 GR20). Applicable only to FLOAT-DECIMAL-16/-34,
/// which are documented non-support (COBOL1564, Annex A.3 item 19), so nothing consumes it yet.</param>
internal readonly record struct UsageClausePhrases(
    bool Unsigned, bool NoSign, FloatEndianness Endianness, FloatEncoding Encoding);
