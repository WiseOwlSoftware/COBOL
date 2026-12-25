      *>--- conformance-case
      *> id: pb524-linage-footing-beyond-page-ok
      *> rules: [SR-13.18.34.3-3, 2014-SR-13.18.34.2-3,
      *>    2002-SR-13.16.32.2-2, 1985-SR-VII.3.7.3-3]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      * The control of pb524-linage-footing-beyond-page: the same program
      * without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2FC65B11B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "pb524n2.prt".
       DATA DIVISION.
       FILE SECTION.
       FD LPF LINAGE IS 5 LINES WITH FOOTING AT 5.
       01 P-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LPF.
           CLOSE LPF.
           STOP RUN.
