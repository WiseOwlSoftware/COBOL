      *>--- conformance-case
      *> id: source-second-operand-alphabetic
      *> rules: [2002-SR-13.16.51.2-2, 2014-SR-13.18.53.2-2,
      *>    SR-13.18.53.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: source-lists-of-working-storage-items
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.53.3 SR2: "If identifier-1 is specified without the
      *> ROUNDED phrase, identifier-1 shall be described such that a MOVE
      *> statement is valid with identifier-1 as the sending operand and the
      *> printable item as the receiving operand."
      *> AL, the second operand, is alphabetic and the printable item is
      *> numeric: no valid MOVE. Fails if only the first operand is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCLIAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "SRCLIAL.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC 9(3) VALUE 5.
       01  M PIC 9(3) VALUE 6.
       01  AL PIC A(3) VALUE "ABC".
       REPORT SECTION.
       RD  R1.
       01  TYPE DE LINE PLUS 1.
           03  PI COLUMN 1 PIC 9 VALUE 1.
<<         03  COLUMNS ARE 5 9 PIC 9(3) SOURCES ARE N AL.
           03  COLUMN 13 PIC 9(4) SOURCE IS N + M.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
