*>--- conformance-case
*> id: pb183-usage-index-constant-record
*> rules: [SR-13.18.60.3-4, 2014-SR-13.18.60.2-4]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: pb183-usage-index-constant-record-control
*> source-format: free
*>---
*> §2023:13.18.60.3 SR4 (§2014:13.18.60.2 SR4): "The INDEX, MESSAGE-TAG,
*> OBJECT REFERENCE, POINTER, FUNCTION-POINTER, and PROGRAM-POINTER phrases
*> shall not be specified in a data item described with the CONSTANT RECORD
*> clause, or in any item subordinate to a data item described with the
*> CONSTANT RECORD clause."
*> The usage INDEX is written in an entry subordinate to the constant
*> record. INDEX is the one of the six phrases that SR14 of the same clause
*> does not name: in an ordinary group the entry is legal.
*> Fails if only the entry with the CONSTANT RECORD clause is checked.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB183H.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 CFG CONSTANT RECORD.
   05 CFG-TAG PIC X(4) VALUE "COBL".
   05 CFG-IX USAGE INDEX. *> <<
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "TAG=" CFG-TAG
    STOP RUN.
