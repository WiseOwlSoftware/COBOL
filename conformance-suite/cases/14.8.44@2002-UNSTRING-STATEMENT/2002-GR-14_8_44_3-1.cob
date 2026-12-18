      *>--- conformance-case
      *> id: 2002-GR-14_8_44_3-1
      *> rules: [2002-GR-14.8.44.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.44.3 GR1 (UNSTRING statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSTR1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SRC  PIC X(8) VALUE "AB,CD;EF".
       01 WS-SEMI PIC X VALUE ";".
       01 F1 PIC X(4).
       01 F2 PIC X(4).
       01 F3 PIC X(4).
       01 D1 PIC X.
       01 D2 PIC X.
       PROCEDURE DIVISION.
           UNSTRING WS-SRC DELIMITED BY "," OR WS-SEMI
               INTO F1 DELIMITER IN D1
                    F2 DELIMITER IN D2
                    F3
           END-UNSTRING
           DISPLAY "[" F1 "][" F2 "][" F3 "]"
           DISPLAY D1 D2
           STOP RUN.
