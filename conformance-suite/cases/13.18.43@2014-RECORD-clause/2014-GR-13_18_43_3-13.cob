      *>--- conformance-case
      *> id: 2014-GR-13_18_43_3-13
      *> rules: [2014-GR-13.18.43.3-13, 2014-GR-13.18.43.3-16]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.43.3 GR13; §2014:13.18.43.3 GR16 (RECORD clause).
      *> An output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r13 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETINTO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "retinto.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD S RECORD IS VARYING IN SIZE FROM 3 TO 20 CHARACTERS.
       01 S20 PIC X(20).
       01 S3 PIC X(3).
       01 S9 PIC X(9).
       WORKING-STORAGE SECTION.
       01 W PIC X(12) JUSTIFIED RIGHT.
       PROCEDURE DIVISION.
       MAIN SECTION.
       MAIN-P.
           SORT S ON ASCENDING KEY S3
               INPUT PROCEDURE IS FEED OUTPUT PROCEDURE IS DRAIN
           STOP RUN.
       FEED SECTION.
       F-P.
           MOVE "BBBbbbbbb" TO S9
           RELEASE S9
           MOVE "AAA" TO S3
           RELEASE S3.
       DRAIN SECTION.
       DR-P.
           MOVE ALL "*" TO W
           RETURN S INTO W AT END CONTINUE END-RETURN
           DISPLAY "[" W "]"
           MOVE ALL "*" TO W
           RETURN S INTO W AT END CONTINUE END-RETURN
           DISPLAY "[" W "]".
