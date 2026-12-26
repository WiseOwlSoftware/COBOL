      *>--- conformance-case
      *> id: pb177-control-occurs
      *> rules: [SR-13.18.16.3-3]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: pb177-control-occurs-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.16.3 SR3: "Data-name-1 shall not be subject to any
      *> OCCURS clauses." The entry of CT has no OCCURS clause and is
      *> not subscripted; CR, the group that contains it, has one.
      *> Fails if only the entry of data-name-1 itself is examined, or
      *> only a subscript. (kb/Work PB177)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB177N3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "PB177N3.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  CG.
           05  CR OCCURS 3 TIMES.
               10  CT PIC X(3) VALUE "AAA".
       REPORT SECTION.
<<     RD  R-1 CONTROL IS CT.
       01  DET-A TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC 9 VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-A.
           TERMINATE R-1.
           CLOSE RPT.
           DISPLAY "DONE".
           STOP RUN.
