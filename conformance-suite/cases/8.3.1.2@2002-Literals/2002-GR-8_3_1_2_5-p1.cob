      *>--- conformance-case
      *> id: 2002-GR-8_3_1_2_5-p1
      *> rules: [2002-GR-8.3.1.2.5-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2.5 p1 (Literals). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FIGCON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM   PIC 9(3) VALUE 123.
       01 WS-ALPHA PIC X(5) VALUE "ABCDE".
       01 WS-Q     PIC X(3) VALUE "abc".
       01 WS-ALL   PIC X(6) VALUE "xxxxxx".
       01  WS-NUM-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE ZERO TO WS-NUM
           MOVE WS-NUM TO WS-NUM-E
           DISPLAY WS-NUM-E
           IF WS-NUM = ZEROS
               DISPLAY "ZERO-EQUAL"
           ELSE
               DISPLAY "ZERO-NOT-EQUAL"
           END-IF
           MOVE SPACES TO WS-ALPHA
           DISPLAY "[" WS-ALPHA "]"
           MOVE QUOTES TO WS-Q
           DISPLAY WS-Q
           MOVE ALL "AB" TO WS-ALL
           DISPLAY WS-ALL
           STOP RUN.
