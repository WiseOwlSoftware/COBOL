*>--- conformance-case
*> id: pb183-usage-index-constant-record-control
*> rules: [SR-13.18.60.3-4, 2014-SR-13.18.60.2-4]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of pb183-usage-index-constant-record: the subordinate entry
*> is a digit of usage DISPLAY.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB183K.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 CFG CONSTANT RECORD.
   05 CFG-TAG PIC X(4) VALUE "COBL".
   05 CFG-IX PIC 9 VALUE 1.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "TAG=" CFG-TAG
    STOP RUN.
