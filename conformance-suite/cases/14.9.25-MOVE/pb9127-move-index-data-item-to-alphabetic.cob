*>--- conformance-case
*> id: pb9127-move-index-data-item-to-alphabetic
*> rules: [SR-14.9.25.3-1]
*> source-format: free
*> portable: unverified
*>---
*> ISO 14.9.25.3 SR1: "The class of identifier-1 or identifier-2 shall not be index, message-tag, object, or pointer." Table 16 has no row for it, so nothing else is said of
*> the pair. RefusalConsequenceTests holds the whole list of messages (kb/Work PB9127).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9127A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 IDX USAGE INDEX.
01 AL PIC A(5).
PROCEDURE DIVISION.
MAIN-P.
    MOVE IDX TO AL.
    STOP RUN.
