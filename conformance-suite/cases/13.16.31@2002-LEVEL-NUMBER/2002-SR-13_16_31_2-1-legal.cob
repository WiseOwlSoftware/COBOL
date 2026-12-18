      *>--- conformance-case
      *> id: 2002-SR-13_16_31_2-1-legal
      *> rules: [2002-SR-13.16.31.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.31.2 SR1 (Level-number). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVLNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-GROUP.
           05 WS-A PIC X(3) VALUE "ABC".
           05 WS-B PIC 9(2) VALUE 42.
       77 WS-C PIC X(4) VALUE "WXYZ".
       01 WS-FLAG PIC X VALUE "Y".
           88 FLAG-ON VALUE "Y".
       PROCEDURE DIVISION.
           DISPLAY WS-GROUP
           DISPLAY WS-C
           IF FLAG-ON
               DISPLAY "ON"
           ELSE
               DISPLAY "OFF"
           END-IF
           STOP RUN.
