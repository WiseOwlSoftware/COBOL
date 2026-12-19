      *>--- conformance-case
      *> id: 2002-SR-14_8_44_2-6
      *> rules: [2002-SR-14.8.44.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.44.2 SR6 (UNSTRING statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SRC PIC X(10) VALUE "AB,CD,EFGH".
       01 WS-A   PIC XX.
       01 WS-B   PIC XX.
       01 WS-C   PIC X(4).
       01 WS-PTR PIC 99.
       01  WS-PTR-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO WS-PTR
           UNSTRING WS-SRC DELIMITED BY ","
               INTO WS-A WS-B
               WITH POINTER WS-PTR
           END-UNSTRING
           DISPLAY WS-A
           DISPLAY WS-B
           MOVE WS-PTR TO WS-PTR-E
           DISPLAY WS-PTR-E
           UNSTRING WS-SRC DELIMITED BY ","
               INTO WS-C
               WITH POINTER WS-PTR
           END-UNSTRING
           DISPLAY WS-C
           MOVE WS-PTR TO WS-PTR-E
           DISPLAY WS-PTR-E
           STOP RUN.
