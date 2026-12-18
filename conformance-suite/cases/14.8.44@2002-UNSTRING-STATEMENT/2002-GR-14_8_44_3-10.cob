      *>--- conformance-case
      *> id: 2002-GR-14_8_44_3-10
      *> rules: [2002-GR-14.8.44.3-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.44.3 GR10 (UNSTRING statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNSTOR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SRC PIC X(6) VALUE "XXABYY".
       01 F1     PIC X(4).
       01 F2     PIC X(4).
       01 D1     PIC X(2).
       01 D2     PIC X(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           UNSTRING WS-SRC DELIMITED BY "AB" OR "A"
               INTO F1 DELIMITER IN D1
                    F2 DELIMITER IN D2
           END-UNSTRING
           DISPLAY "[" F1 "][" D1 "][" F2 "][" D2 "]"
           UNSTRING WS-SRC DELIMITED BY "A" OR "AB"
               INTO F1 DELIMITER IN D1
                    F2 DELIMITER IN D2
           END-UNSTRING
           DISPLAY "[" F1 "][" D1 "][" F2 "][" D2 "]"
           STOP RUN.
