## Inventory anchors follow the ElementaryMoveConverter move (PB6321 review leads)

The review of the PB6321 extract found inventory rows that still anchored `MoveEmitter.cs#ConvertSource` (and `#SendingCharacters`, `#AllLiteralNumber`, ...): the file still calls the member, and the inventory resolver accepts any code token of a file, so the anchor stayed green while it named the caller.

Twenty rows (12 in inventory, 6 in inventory-2002, 2 in inventory-1985) were found mechanically (every `code-location` entry of the form `MoveEmitter.cs#<moved member>`) and re-sited to `ElementaryMoveConverter.cs` by three `record_verdicts` batches. `pb53_by_content_move_rules.cob`'s comment now names `ElementaryMoveConverter.ConvertSource`.

Drift test: `SpecTraceabilityInventoryDriftTests.NoCodeLocation_AnchorsACallOfAMemberDeclaredInASiblingFile` refuses an anchor whose file only calls a member that a sibling file of the same directory declares. 274 older anchors of the same shape (other files, partial classes included) are the baseline `tests/doc-facts/anchored-callers-baseline.json`, which may only shrink (kb/Work PB7020 owns the debt): a new call-site anchor is red, and so is a baselined entry that no longer is one.

`CallSiteAnchors_CatchesAnAnchorIntoTheCallerOfAMovedMember` plants a caller and a declaring sibling in a scratch tree and shows the detector flags the caller's anchor and nothing else (the declaring file, the caller's own member, a name no sibling declares, a qualified name).
