## PB6488: the two-arm citation ratchet counts EditionInfo's calls only; the sweep is cut into seven counted slices

EcRaiseSite's, SpecialNamesBinder's literal rules' and CommunicationBinder's own `Cite` methods were counted as two-arm EditionInfo calls. They are renamed `Citation` and `DesignatedCitation`, a drift fact refuses any other `Cite` declaration, and the baseline falls from 679 to 663 with no message changed. PB6488 is recut into seven slices, each a landing that lowers the ratchet by its count.
