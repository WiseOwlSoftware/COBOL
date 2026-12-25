      *>--- conformance-case
      *> id: pb1306-varying-name-defined-twice-in-entry
      *> rules: [SR-13.18.64.3-2, 2014-SR-13.18.64.2-2,
      *>    2002-SR-13.16.62.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: varying-two-names-in-one-clause-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.64.3 SR2 (§2014:13.18.64.2 and §2002:13.16.62.2
      *> likewise): "Data-name-1 shall not be defined elsewhere in the
      *> source element"
      *> except as data-name-1 of a VARYING clause of an entry that is
      *> not subordinate. The second K of the clause is a second
      *> definition of the word within the one entry (kb/Work PB1306).
      *> Fails if only the first data-name-1 of a clause is checked, or
      *> if only the subordinate entries are searched for another one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1306N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb1306n2.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       REPORT SECTION.
       RD  R1.
       01  DET-A TYPE DE.
           02  LINE PLUS 1.
<<             03  COLUMN 1 PIC 9 OCCURS 3 STEP 3 VARYING K K FROM 2
                   SOURCE K.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT
           INITIATE R1
           GENERATE DET-A
           TERMINATE R1
           CLOSE RPT
           DISPLAY "GENERATED"
           STOP RUN.
