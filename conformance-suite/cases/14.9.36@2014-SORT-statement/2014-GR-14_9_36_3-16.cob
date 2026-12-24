      *>--- conformance-case
      *> id: 2014-GR-14_9_36_3-16
      *> rules: [2014-GR-14.9.36.3-16]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:14.9.36.3 GR16 (SORT statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR16N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
      *> The sequence is named, so no order rests on the native one.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SW.TMP".
           SELECT GE ASSIGN TO "GE.DAT".
           SELECT GB ASSIGN TO "GB.DAT".
           SELECT BE ASSIGN TO "GE.DAT".
           SELECT BB ASSIGN TO "GB.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD SW RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS.
       01 SL PIC X(6).
       01 SS PIC X(2).
       FD GE.
       01 GER PIC ZZ9 USAGE NATIONAL.
       FD GB.
       01 GBR PIC 1(3) USAGE NATIONAL.
       FD BE.
       01 BER PIC X(6).
       FD BB.
       01 BBR PIC X(6).
       WORKING-STORAGE SECTION.
       01 I PIC 99.
       01 B PIC 999.
       01 BX REDEFINES B PIC XXX.
       PROCEDURE DIVISION.
       MAIN.
           SORT SW ASCENDING KEY SS
               INPUT PROCEDURE FEED GIVING GE GB.
           OPEN INPUT BE. READ BE AT END CONTINUE END-READ.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 6
               COMPUTE B = FUNCTION ORD (BER (I:1)) - 1
               DISPLAY BX
           END-PERFORM.
           CLOSE BE.
           OPEN INPUT BB. READ BB AT END CONTINUE END-READ.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 6
               COMPUTE B = FUNCTION ORD (BBR (I:1)) - 1
               DISPLAY BX
           END-PERFORM.
           CLOSE BB.
           STOP RUN.
       FEED.
           MOVE X"0031" TO SS. RELEASE SS.
