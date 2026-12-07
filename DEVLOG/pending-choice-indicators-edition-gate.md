## A construct the edition gate refuses is not also judged by the repetition rule

PB6881 (found by the round-1 review of train-20261207T130042Z, lead R1-4). At `--std 85`, `PROGRAM-ID. P IS RECURSIVE RECURSIVE.`
drew the gate's COBOL0885 and a COBOL2104 from `ChoiceIndicators.AtMostOnce` about a phrase the edition lacks. The re-probe on this
tree reproduced it for RECURSIVE, GOBACK RAISING, the GOBACK status phrase and FOR ALPHANUMERIC at 85, and PREFIXED at 2002
(OPTIONS INITIALIZE at 2014 has the same shape, found by the sweep of callers).

Fix at the one reader: the count overload of `AtMostOnce` takes the construct row the gate reports the alternative under and is
silent when `ConstructRegistry.GateErrorCodeAt` returns an error code at the edition in force. That is the gate's own verdict, so a
permissive edition (gate only warns) still gets COBOL2104. The array overload, `ForPhrasePair` and `AlphabetPair` pass the row
through. The parameter is required, never defaulted; INITIAL, COMMON and the ClosedFormatPass rows pass `null` (in force at every
edition). Ten call sites updated.

Tests: `ChoiceIndicatorsEditionGateTests` (12 cases): below the introducing edition each construct draws its gate code and no
COBOL2104; at 2023 the same program still draws COBOL2104. Unit filter (this class, ForPhrasePairDriftTests,
ClauseCardinalityDriftTests): 23 passed. TwoArmCite ratchet: 7 passed. semgrep verify: PASS.
