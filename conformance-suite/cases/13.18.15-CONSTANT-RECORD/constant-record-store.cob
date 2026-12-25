*>--- conformance-case
*> id: constant-record-store
*> rules: [2014-GR-13.18.15-p1, GR-8.6.4-p13, GR-13.18.15.1-p1, 2014-GR-8.6.3-p13]
*> flag: {kind: syntax, at: {from: 2014}, why: "the receiving item and its description are in the text"}
*> control: constant_record_store_control
*> source-format: free
*>---
*> ISO 1989:2023 13.18.15.3 SR2 - neither a CONSTANT RECORD's subject nor any subordinate shall be
*> specified as a receiving data item; the structured constant's content cannot be modified
*> (COBOL1548).
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGKC04.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 CFG CONSTANT RECORD.
   05 CFG-TAG PIC X(4) VALUE "COBL".
PROCEDURE DIVISION.
MAIN.
    MOVE "XXXX" TO CFG-TAG. *> <<
    STOP RUN.
