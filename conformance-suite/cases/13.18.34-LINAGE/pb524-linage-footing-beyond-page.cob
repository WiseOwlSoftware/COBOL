      *>--- conformance-case
      *> id: pb524-linage-footing-beyond-page
      *> rules: [SR-13.18.34.3-3, 2014-SR-13.18.34.2-3,
      *>    2002-SR-13.16.32.2-2, 1985-SR-VII.3.7.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb524-linage-footing-beyond-page-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      * §2023:13.18.34.3 SR3: "Integer-2 shall not be greater than
      * integer-1." (§2002:13.16.32.2 SR2 and §2014:13.18.34.2 SR3 say the
      * same.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB524N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "pb524n2.prt".
       DATA DIVISION.
       FILE SECTION.
<<     FD LPF LINAGE IS 5 LINES WITH FOOTING AT 7.
       01 P-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LPF.
           CLOSE LPF.
           STOP RUN.
