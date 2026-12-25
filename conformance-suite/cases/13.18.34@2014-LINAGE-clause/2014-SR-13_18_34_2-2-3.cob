      *>--- conformance-case
      *> id: 2014-SR-13_18_34_2-2-3
      *> rules: [SR-13.18.34.3-2, 2014-SR-13.18.34.2-2,
      *>    2002-SR-13.16.32.2-1, 1985-SR-VII.3.7.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: 2014-SR-13_18_34_2-2-3-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.34.3 SR2: "Data-name-1, data-name-2, data-name-3, and
      *> data-name-4 shall reference elementary unsigned numeric integer
      *> data items." (§2002:13.16.32.2 SR1 and §2014:13.18.34.2 SR2
      *> require the same.)
      *> This leg (elementary): the operand is a group item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LS2C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "lin.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  LPF LINAGE IS 9 LINES
<<         LINES AT BOTTOM W.
       01  P-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  W.
           02  W1 PIC 99 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P0.
           OPEN OUTPUT LPF
           CLOSE LPF
           STOP RUN.
