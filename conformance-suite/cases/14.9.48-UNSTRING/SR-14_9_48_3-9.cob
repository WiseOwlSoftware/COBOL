      *>--- conformance-case
      *> id: SR-14_9_48_3-9
      *> rules: [SR-14.9.48.3-9]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.48.3 SR9 (UNSTRING statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSDLM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SRC PIC X(6) VALUE "AB,CD;".
       01 WS-A   PIC X(3).
       01 WS-B   PIC X(3).
       01 WS-D1  PIC X(1).
       01 WS-D2  PIC X(1).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "***" TO WS-A WS-B
           MOVE "*" TO WS-D1 WS-D2
           UNSTRING WS-SRC DELIMITED BY "," OR ";"
               INTO WS-A DELIMITER IN WS-D1
                    WS-B DELIMITER IN WS-D2
           END-UNSTRING
           DISPLAY "[" WS-A "][" WS-D1 "]"
           DISPLAY "[" WS-B "][" WS-D2 "]"
           STOP RUN.
