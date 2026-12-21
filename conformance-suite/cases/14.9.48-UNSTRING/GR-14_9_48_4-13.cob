      *>--- conformance-case
      *> id: GR-14_9_48_4-13
      *> rules: [GR-14.9.48.4-13]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.48.4 GR13 (UNSTRING statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SRC  PIC X(9) VALUE "AB,CDE,FG".
       01 WS-A    PIC XX.
       01 WS-B    PIC XXX.
       01 WS-P    PIC 99.
       01  WS-P-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO WS-P
           UNSTRING WS-SRC DELIMITED BY ","
               INTO WS-A WS-B
               WITH POINTER WS-P
           END-UNSTRING
           DISPLAY WS-A
           DISPLAY WS-B
           MOVE WS-P TO WS-P-E
           DISPLAY WS-P-E
           MOVE 4 TO WS-P
           UNSTRING WS-SRC DELIMITED BY ","
               INTO WS-B
               WITH POINTER WS-P
           END-UNSTRING
           DISPLAY WS-B
           MOVE WS-P TO WS-P-E
           DISPLAY WS-P-E
           STOP RUN.
