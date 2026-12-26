// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding.StatementRules;

/// <summary>The syntax rules of the WRITE statement's ADVANCING and END-OF-PAGE phrases (§2023:14.9.51.3).</summary>
internal sealed class WriteRules(EditionContext edition)
{
    /// <summary>§2023:14.9.51.3 SR19 (the silent-drop bug class) — the END-OF-PAGE / NOT END-OF-PAGE phrase requires
    /// a LINAGE clause in the file's file description entry.</summary>
    public bool CheckWriteEopLinage(FileModel file)
    {
        if (file.Linage is not null) return true;
        edition.Error(DiagnosticArms.WriteEndOfPageWithoutLinage.WriteEndPageFileWhoseFile, file.DisplayName);
        return false;
    }

    /// <summary>§2023:14.9.51.3 SR18 — <i>"The phrases ADVANCING PAGE and END-OF-PAGE shall not both be specified in a
    /// single WRITE statement."</i> The END-OF-PAGE phrase is the AT phrase (GR27 b)'s imperative-statement-1);
    /// SR19 and GR28 name the NOT END-OF-PAGE phrase separately, so the caller passes true only when the WRITE
    /// carries ADVANCING PAGE AND the AT phrase.</summary>
    public bool CheckWriteEopAdvancingPage(bool advancingPageWithAtEop)
    {
        if (!advancingPageWithAtEop) return true;
        edition.Error(DiagnosticArms.WriteAdvancingPageWithEndOfPage.TwoNotBothSpecifiedSingleWrite);
        return false;
    }

    /// <summary>§2023:14.9.51.3 SR17 — <i>"The BEFORE and AFTER phrases shall not both be specified if the PAGE
    /// phrase is specified."</i> The pair itself is a COBOL-2023 addition (Annex §2023:E.3.3 item 2, gated in
    /// <c>VersionConformancePass</c>); this is the one SYNTAX rule that narrows it, and it lives here beside
    /// SR18 and SR19 rather than inside the WRITE binder's operand plumbing.</summary>
    public bool CheckWriteBeforeAfterPage(bool bothWords, bool advancingPage)
    {
        if (!(bothWords && advancingPage)) return true;
        edition.Error(DiagnosticArms.WriteBeforeAfterAdvancingPage.BeforeAfterPhrasesNotBothSpecified);
        return false;
    }

    /// <summary>§2023:14.9.51.3 SR13 — with a LINAGE clause, the ADVANCING phrase shall not name a SPECIAL-NAMES
    /// mnemonic (the caller resolves the mnemonic test through the per-unit registry).</summary>
    public bool CheckWriteAdvancingMnemonic(FileModel file, bool advancingNamesMnemonic)
    {
        if (!(file.Linage is not null && advancingNamesMnemonic)) return true;
        edition.Error(DiagnosticArms.IoStatementOperandRule.WriteAdvancingMnemonicNameFileWhose, file.DisplayName);
        return false;
    }
}
