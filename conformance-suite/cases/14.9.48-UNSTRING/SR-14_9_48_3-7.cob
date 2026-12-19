      *>--- conformance-case
      *> id: SR-14_9_48_3-7
      *> rules: [SR-14.9.48.3-7]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.48.3 SR7 (UNSTRING statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSTDLM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SRC PIC X(6) VALUE "AB,CDE".
       01 WS-A   PIC X(5).
       01 WS-B   PIC X(5).
       01 WS-D1  PIC X(1).
       01 WS-D2  PIC X(1).
       01 WS-C1  PIC 9(1).
       01 WS-C2  PIC 9(1).
       01  WS-C1-E PIC X.
       01  WS-C2-E PIC X.
       PROCEDURE DIVISION.
           MOVE "*" TO WS-D1 WS-D2
           MOVE 0 TO WS-C1 WS-C2
           UNSTRING WS-SRC DELIMITED BY ","
               INTO WS-A DELIMITER IN WS-D1 COUNT IN WS-C1
                    WS-B DELIMITER IN WS-D2 COUNT IN WS-C2
           END-UNSTRING
           DISPLAY "A=[" WS-A "]"
           DISPLAY "D1=[" WS-D1 "]"
           MOVE WS-C1 TO WS-C1-E
           DISPLAY "C1=" WS-C1-E
           DISPLAY "B=[" WS-B "]"
           DISPLAY "D2=[" WS-D2 "]"
           MOVE WS-C2 TO WS-C2-E
           DISPLAY "C2=" WS-C2-E
           STOP RUN.
