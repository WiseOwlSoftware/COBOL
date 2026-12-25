      *>--- conformance-case
      *> id: c13r-source-alphabetic-to-numeric-flagged
      *> rules: [2002-SR-13.16.51.2-2, 2014-SR-13.18.53.2-2,
      *>     SR-13.18.53.3-2, 1985-SR-XIII.3.18.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13r-source-clause-legal
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.53.3 SR2 "If identifier-1 is specified without the
      *> ROUNDED phrase, identifier-1 shall be described such that a MOVE
      *> statement is valid with identifier-1 as the sending operand and
      *> the printable item as the receiving operand."
      *> A MOVE of an alphabetic item to a numeric one is not valid.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RSO01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "c13rsrc.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORTS ARE R1 R2.
       WORKING-STORAGE SECTION.
       01  N PIC 9(3) VALUE 5.
       01  M PIC 9(3) VALUE 6.
       01  AL PIC A(3) VALUE "ABC".
       01  XS PIC X(3) VALUE "ABC".
       REPORT SECTION.
       RD  R1 CONTROL IS FINAL PAGE LIMIT 20 LINES.
       01  D1 TYPE DE LINE PLUS 1.
<<         03  COLUMN 1 PIC 9(3) SOURCE IS AL.
           03  PI COLUMN 13 PIC 9 VALUE 1.
           03  COLUMN 15 PIC 9(3) SOURCE IS N.
           03  COLUMN 23 PIC 9(3) SOURCE IS LINE-COUNTER OF R1.
           03  COLUMN 43 PIC 9(3) SOURCE IS N.
       01  TYPE CF FINAL LINE PLUS 1.
           03  SC COLUMN 1 PIC 9(4) SUM N.
           03  COLUMN 6 PIC 9(4) SOURCE IS SC.
       RD  R2 CONTROL IS FINAL PAGE LIMIT 20 LINES.
       01  D2 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC 9(3) SOURCE IS M.
       01  TYPE CF FINAL LINE PLUS 1.
           03  SC2 COLUMN 1 PIC 9(4) SUM M.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
