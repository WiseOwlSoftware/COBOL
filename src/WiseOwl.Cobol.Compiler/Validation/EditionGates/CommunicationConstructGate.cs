// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Validation.EditionGates;

/// <summary>The edition gate of <c>CobolCommunication.g4</c>: the 1985 communication module and the statements it defines.</summary>
internal sealed class CommunicationConstructGate(ConformanceWalk walk) : ConstructGate(walk)
{
    /// <inheritdoc/>
    public override void Register(ConstructGateMap map)
    {
        map.On<CobolParserCore.CommunicationSectionContext>(CheckCommunicationSection);
        map.On<CobolParserCore.AcceptMessageCountStatementContext>(CheckAcceptMessageCountStatement);
        map.On<CobolParserCore.EnableStatementContext>(CheckEnableStatement);
        map.On<CobolParserCore.DisableStatementContext>(CheckDisableStatement);
        map.On<CobolParserCore.PurgeStatementContext>(CheckPurgeStatement);
        map.On<CobolParserCore.CommunicationReceiveStatementContext>(CheckCommunicationReceiveStatement);
        map.On<CobolParserCore.CommunicationSendStatementContext>(CheckCommunicationSendStatement);
        map.On<CobolParserCore.CommunicationKeyPhraseContext>(CheckCommunicationKeyPhrase);
    }

    /// <summary>The communication facility (ISO/IEC 1989:2002 Annex A): accepted at COBOL-85, obsolete at 2002, deleted by 2014, each of its
    /// constructs gated on recognition because every rule is the union grammar, so a statement is named even where no communication section declares its cd-name.</summary>
    private void CheckCommunicationSection(CobolParserCore.CommunicationSectionContext ctx) =>
        Check(Constructs.CommunicationFacilityRemoved2014, "the COMMUNICATION SECTION");

    private void CheckAcceptMessageCountStatement(CobolParserCore.AcceptMessageCountStatementContext ctx) =>
        Check(Constructs.CommunicationFacilityRemoved2014, "the ACCEPT MESSAGE COUNT statement");

    private void CheckEnableStatement(CobolParserCore.EnableStatementContext ctx) =>
        Check(Constructs.CommunicationFacilityRemoved2014, "the ENABLE statement");

    private void CheckDisableStatement(CobolParserCore.DisableStatementContext ctx) =>
        Check(Constructs.CommunicationFacilityRemoved2014, "the DISABLE statement");

    private void CheckPurgeStatement(CobolParserCore.PurgeStatementContext ctx) =>
        Check(Constructs.CommunicationFacilityRemoved2014, "the PURGE statement");

    private void CheckCommunicationReceiveStatement(CobolParserCore.CommunicationReceiveStatementContext ctx) =>
        Check(Constructs.CommunicationFacilityRemoved2014, "the RECEIVE statement (communication facility)");

    private void CheckCommunicationSendStatement(CobolParserCore.CommunicationSendStatementContext ctx) =>
        Check(Constructs.CommunicationFacilityRemoved2014, "the SEND statement (communication facility)");

    /// <summary>The COBOL-85 password of ENABLE and DISABLE, which ISO/IEC 1989:2002 A.2.2.1 and A.2.3.1 do not print.</summary>
    private void CheckCommunicationKeyPhrase(CobolParserCore.CommunicationKeyPhraseContext ctx) =>
        Check(Constructs.CommunicationKeyPhraseRemoved2002, "the KEY phrase");
}
