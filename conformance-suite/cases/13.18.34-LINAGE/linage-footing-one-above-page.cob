      *>--- conformance-case
      *> id: linage-footing-one-above-page
      *> rules: [SR-13.18.34.3-3, 2014-SR-13.18.34.2-3,
      *>    2002-SR-13.16.32.2-2, 1985-SR-VII.3.7.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb524-linage-footing-beyond-page-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.34.3 SR3: "Integer-2 shall not be greater than
      *> integer-1." Integer-2 is one more than integer-1, 6 on a page
      *> of 5 lines. The control has 5 on 5. Fails if the comparison
      *> allows the line after the page body.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINFT6.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "linft6.prt".
       DATA DIVISION.
       FILE SECTION.
<<     FD LPF LINAGE IS 5 LINES WITH FOOTING AT 6.
       01 P-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LPF.
           CLOSE LPF.
           STOP RUN.
