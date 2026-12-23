      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_107
      *> rules: [2002-GR-14.5.12.1.5-T14.107,
      *>    2014-GR-14.6.12.1.5-T14.118]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 107 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SORT-MERGE-ACTIVE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SMACT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S1 ASSIGN TO "S1".
           SELECT S2 ASSIGN TO "S2".
       DATA DIVISION.
       FILE SECTION.
       SD S1.
       01 R1 PIC X(4).
       SD S2.
       01 R2 PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-ACTIVE.
       D1-P.
           DISPLAY "CAUGHT".
       END DECLARATIVES.
       M SECTION.
       M-P.
           DISPLAY "BEFORE"
           SORT S1 ON ASCENDING KEY R1
               INPUT PROCEDURE IS IN1
               OUTPUT PROCEDURE IS OUT1
           DISPLAY "AFTER"
           STOP RUN.
       IN1 SECTION.
       IN1-P.
           SORT S2 ON ASCENDING KEY R2
               INPUT PROCEDURE IS IN2
               OUTPUT PROCEDURE IS OUT2.
       IN2 SECTION.
       IN2-P.
           CONTINUE.
       OUT2 SECTION.
       OUT2-P.
           CONTINUE.
       OUT1 SECTION.
       OUT1-P.
           CONTINUE.
