*>--- conformance-case
*> id: pb5713-condition-name-table-value
*> rules: [FMT-13.16.2, SR-13.16.3-24, 2014-SR-13.18.63.2-10,
*>    2002-SR-13.16.61.2-9]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb5713-condition-name-table-value-ok
*> source-format: free
*>---
      *> §2002:13.16.61.2 SR9 and §2014:13.18.63.2 SR10: "Formats 1 and 2
      *> shall not be specified in a condition-name entry."
      *> B-TWO is a condition-name entry written in the table format
      *> (VALUES ... FROM).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5713TV.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 H.
   05 B PIC 9 OCCURS 2 VALUE 2.
      88 B-TWO VALUES 2 FROM (1) TO (2). *> <<
PROCEDURE DIVISION.
    IF B-TWO (1) DISPLAY "B IS TWO" END-IF
    SET B-TWO (1) TO TRUE
    DISPLAY "DONE"
    STOP RUN.
