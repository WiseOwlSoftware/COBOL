; Unshipped analyzer release
; https://github.com/dotnet/roslyn-analyzers/blob/main/src/Microsoft.CodeAnalysis.Analyzers/ReleaseTrackingAnalyzers.Help.md

### New Rules

Rule ID | Category | Severity | Notes
--------|----------|----------|-------
WOCA0001 | WiseOwl.Editions | Error | EditionCiteAnalyzer: a string chosen by edition outside EditionInfo.Cite
WOCA0002 | WiseOwl.Editions | Error | EditionCiteAnalyzer: an edition-derived member another assembly can read is not marked [EditionDerived]
WOCA0004 | WiseOwl.Editions | Error | EditionCiteSlotAnalyzer: a citation written for an edition is not the one EditionInfo.Cite chooses at that edition
WOCA0005 | WiseOwl.Messages | Error | InterpolatedMethodGroupAnalyzer: a method group spliced into a string
WOCA0006 | WiseOwl.Emit | Error | ConvertedFamilyRawTextAnalyzer: raw C# text in a member of a Converted emit family
WOCA0007 | WiseOwl.Emit | Error | ConvertedFamilyRawTextAnalyzer: the table of Converted emit families' sources is missing
WOCA0008 | WiseOwl.Emit | Error | ConvertedFamilyRawTextAnalyzer: a table entry of the Converted emit families names no source file or member
WOCA0009 | WiseOwl.Emit | Error | DroppedStatementsAnalyzer: the statements a lowering returns are discarded
