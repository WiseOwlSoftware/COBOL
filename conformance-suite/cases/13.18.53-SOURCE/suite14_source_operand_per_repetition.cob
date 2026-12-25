      *>--- conformance-case
      *> id: suite14_source_operand_per_repetition
      *> rules: [GR-13.18.53.4-4, 2014-GR-13.18.53.3-4,
      *>    2002-GR-13.16.51.3-4]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> A SOURCE clause with two operands for a printable item that is
      *> repeated twice: "successive operands are assigned to successive
      *> repeating printable items" (§2014:13.18.53.3 GR4,
      *> §2023:13.18.53.4 GR4), so both operands are evaluated when the
      *> line is printed. The report file is the implementor's and is not
      *> read: each operand is a function that marks its own place in
      *> S14SRCX. The third place has no operand.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. S14SRCF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S14SRCX IS EXTERNAL.
           05  S14SRCT PIC X OCCURS 3.
       LINKAGE SECTION.
       01  N PIC 9.
       01  R PIC 99.
       PROCEDURE DIVISION USING N RETURNING R.
       MAIN-P.
           MOVE "Y" TO S14SRCT (N).
           MOVE N TO R.
           GOBACK.
       END FUNCTION S14SRCF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14SRCO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION S14SRCF.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "s14srco.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-P.
       WORKING-STORAGE SECTION.
       01  S14SRCX IS EXTERNAL.
           05  S14SRCT PIC X OCCURS 3.
       REPORT SECTION.
       RD  R-P PAGE LIMIT 20 LINES.
       01  DET TYPE IS DETAIL LINE PLUS 1.
           03  COLUMNS ARE 1 5 PIC 9(2)
                   SOURCES ARE (FUNCTION S14SRCF (1))
                               (FUNCTION S14SRCF (2)).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "NNN" TO S14SRCX.
           OPEN OUTPUT PRT.
           INITIATE R-P.
           GENERATE DET.
           TERMINATE R-P.
           CLOSE PRT.
           DISPLAY "OPERANDS " S14SRCX.
           STOP RUN.
       END PROGRAM S14SRCO.
