      *>--- conformance-case
      *> id: 2014-GR-13_18_34_3-3-2
      *> rules: [2014-GR-13.18.34.3-3]
      *> accept: [2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.34.3 GR3 (LINAGE clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LG3B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "lin.prt" FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  LPF LINAGE IS 5 LINES WITH FOOTING AT WS-FT.
       01  P-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-FT PIC 99 VALUE 5.
       01  FS PIC XX VALUE "??".
       PROCEDURE DIVISION.
       DECLARATIVES.
       E SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON LPF.
       E-P.
           DISPLAY "USE " FS.
       END DECLARATIVES.
       M SECTION.
       M-P.
           OPEN OUTPUT LPF
           DISPLAY "OPEN " FS
           CLOSE LPF
           STOP RUN.
