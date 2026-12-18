      *>--- conformance-case
      *> id: 2002-SR-8_3_1_2_5_2-3
      *> rules: [2002-SR-8.3.1.2.5.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2.5.2 SR3 (Figurative constant values). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FIGALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(5).
       01 WS-Y PIC X(4).
       PROCEDURE DIVISION.
           MOVE ALL "AB" TO WS-X
           MOVE ALL "XYZ" TO WS-Y
           DISPLAY "[" WS-X "]"
           DISPLAY "[" WS-Y "]"
           IF WS-X = ALL "AB"
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
