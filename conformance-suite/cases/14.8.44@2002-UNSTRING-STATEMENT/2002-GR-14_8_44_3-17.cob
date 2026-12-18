      *>--- conformance-case
      *> id: 2002-GR-14_8_44_3-17
      *> rules: [2002-GR-14.8.44.3-17]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.44.3 GR17 (UNSTRING statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSOVF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SRC   PIC X(7) VALUE "ABC,DEF".
       01 WS-A     PIC X(3) VALUE SPACES.
       01 WS-B     PIC X(3) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           UNSTRING WS-SRC DELIMITED BY ","
               INTO WS-A WS-B
               ON OVERFLOW
                   DISPLAY "OVERFLOW"
               NOT ON OVERFLOW
                   DISPLAY "NO OVERFLOW"
           END-UNSTRING
           DISPLAY "A=" WS-A
           DISPLAY "B=" WS-B
           MOVE SPACES TO WS-A WS-B
           UNSTRING WS-SRC DELIMITED BY ","
               INTO WS-A WS-B
               ON OVERFLOW
                   DISPLAY "OVERFLOW 2"
           END-UNSTRING
           DISPLAY "AFTER 2 " WS-A WS-B
           STOP RUN.
