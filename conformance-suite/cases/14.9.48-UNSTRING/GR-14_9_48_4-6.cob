      *>--- conformance-case
      *> id: GR-14_9_48_4-6
      *> rules: [GR-14.9.48.4-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.48.4 GR6 (UNSTRING statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSTALLY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SRC   PIC X(4) VALUE "XY,Z".
       01 WS-A     PIC XX   VALUE "AA".
       01 WS-B     PIC XX   VALUE "BB".
       01 WS-C     PIC XX   VALUE "QQ".
       01 WS-T     PIC 99   VALUE 10.
       01 WS-SRC2  PIC X(8) VALUE "AB,CD,EF".
       01 WS-T2    PIC 99   VALUE 5.
       01  WS-T-E PIC Z9.
       01  WS-T2-E PIC Z9.
       PROCEDURE DIVISION.
           UNSTRING WS-SRC DELIMITED BY ","
               INTO WS-A WS-B WS-C
               TALLYING IN WS-T
           END-UNSTRING
           MOVE WS-T TO WS-T-E
           DISPLAY "T=" WS-T-E
           DISPLAY "A=[" WS-A "] B=[" WS-B "] C=[" WS-C "]"
           UNSTRING WS-SRC2 DELIMITED BY ","
               INTO WS-A WS-B WS-C
               TALLYING IN WS-T2
           END-UNSTRING
           MOVE WS-T2 TO WS-T2-E
           DISPLAY "T2=" WS-T2-E
           DISPLAY "A=[" WS-A "] B=[" WS-B "] C=[" WS-C "]"
           STOP RUN.
