      *>--- conformance-case
      *> id: 2014-SR-14_9_32_2-2
      *> rules: [2014-SR-14.9.32.2-2]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:14.9.32.2 SR2 (RETURN statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RT2ARM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
      *> The sequence is named, so no order rests on the native one.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S1 ASSIGN TO "rt2a.srt".
           SELECT S2 ASSIGN TO "rt2b.srt".
       DATA DIVISION.
       FILE SECTION.
       SD S1.
       01 R1 PIC X(4).
       SD S2.
       01 R2A PIC N(2).
       01 R2B PIC N(2).
       WORKING-STORAGE SECTION.
       01 WN PIC 9(4).
       01 WNE PIC Z(3)9.
       01 WNAT PIC N(2).
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           SORT S1 ON ASCENDING KEY R1
               INPUT PROCEDURE IN1 OUTPUT PROCEDURE OUT1
           SORT S2 ON ASCENDING KEY R2A
               INPUT PROCEDURE IN2 OUTPUT PROCEDURE OUT2
           STOP RUN.
       IN1 SECTION.
       I1.
           MOVE "0042" TO R1
           RELEASE R1.
       OUT1 SECTION.
       O1.
           RETURN S1 INTO WN AT END CONTINUE END-RETURN
           MOVE WN TO WNE
           DISPLAY "A=" WNE.
       IN2 SECTION.
       I2.
           MOVE N"AB" TO R2A
           RELEASE R2A.
       OUT2 SECTION.
       O2.
           RETURN S2 INTO WNAT AT END CONTINUE END-RETURN
           IF WNAT = N"AB"
               DISPLAY "B=NATIONAL"
           ELSE
               DISPLAY "B=WRONG"
           END-IF.
