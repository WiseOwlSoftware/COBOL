// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// ⛔ ONE RULE WITH ITS CITATION IN EACH EDITION, passed as DATA to a screen shared by several statements (kb/Work PB4950,
/// PB6488): the caller names the rule of every edition, 1985, 2002, 2014 and 2023, and the screen renders the edition in force
/// through <see cref="EditionInfo.Cite"/>. A shared screen takes this instead of a pre-rendered <c>string clause</c>, and every
/// arm is a required argument, so a statement that asks the screen cannot leave an edition citing another edition's clause.
/// <para>Each citation is in the edition form of (<c>§1985:VI.6.6.3 SR1</c>, <c>§2023:14.9.2.3 SR4</c>, <c>§2002:14.8.2.2 SR4</c>,
/// <c>§2014:14.9.2.2 SR4</c>) and is checked by <c>scripts/spec/audit_code_citations.py</c>.</para>
/// </summary>
internal readonly record struct EditionRule(string In1985, string InLater, string In2002, string In2014)
{
    /// <summary>The citation of the edition in force, without the "ISO " lead-in.</summary>
    public string In(EditionInfo edition) => edition.Cite(In1985, InLater, In2002, In2014);
}
