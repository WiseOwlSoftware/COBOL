      *>--- conformance-case
      *> id: 2002-SR-14_8_44_2-4
      *> rules: [2002-SR-14.8.44.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.44.2 SR4 (UNSTRING statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSTR4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SRC   PIC X(10) VALUE "ABC,123,XY".
       01 WS-ALPHA PIC A(5).
       01 WS-NUM   PIC 9(5).
       01 WS-AN    PIC X(4).
       01  WS-NUM-E PIC ZZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           UNSTRING WS-SRC DELIMITED BY ","
               INTO WS-ALPHA WS-NUM WS-AN
           END-UNSTRING
           DISPLAY "[" WS-ALPHA "]"
           MOVE WS-NUM TO WS-NUM-E
           DISPLAY WS-NUM-E
           DISPLAY "[" WS-AN "]"
           STOP RUN.
