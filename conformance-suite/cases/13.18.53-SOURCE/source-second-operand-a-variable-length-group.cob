      *>--- conformance-case
      *> id: source-second-operand-a-variable-length-group
      *> rules: [2014-SR-13.18.53.2-8, SR-13.18.53.3-8]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: source-two-fixed-length-groups
      *> requires: [A.4.5, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.53.3 SR8: "Identifier-1 shall not reference a
      *> variable-length group."
      *> FG, the first operand, is a group of fixed length; VG, the second,
      *> contains a dynamic-length elementary item. Fails if only the first
      *> operand is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCLIVG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "SRCLIVG.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  FG.
           05  FD1 PIC X(2) VALUE "AB".
       01  FH.
           05  FD2 PIC X(2) VALUE "CD".
       01  VG.
           05  VD PIC X DYNAMIC LENGTH.
       REPORT SECTION.
       RD  R1.
       01  TYPE DE LINE PLUS 1.
<<         03  COLUMNS ARE 1 5 PIC X(2) SOURCES ARE FG VG.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
