      *>--- conformance-case
      *> id: GR-14_2_3-1
      *> rules: [GR-14.2.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.2.3 GR1 (Procedure division structure). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "F1DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       D-PARA.
           DISPLAY "DECL".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       P1.
           DISPLAY "FIRST".
       P2.
           DISPLAY "SECOND".
       P3.
           DISPLAY "THIRD".
           STOP RUN.
