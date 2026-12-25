      *>--- conformance-case
      *> id: 2002-SR-8_8_4_1_2_2-1
      *> rules: [2002-SR-8.8.4.1.2.2-1, 2014-GR-8.8.4.1.2.3-1,
      *>    2014-SR-8.8.4.1.2.2-1, 2002-GR-8.8.4.1.2.3-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.2.2 SR1 (Boolean condition). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1 VALUE B"1".
       01 B0 PIC 1 VALUE B"0".
       PROCEDURE DIVISION.
           IF B1 B-AND B0
              DISPLAY "AND TRUE"
           ELSE
              DISPLAY "AND FALSE"
           END-IF
           IF B1 B-OR B0
              DISPLAY "OR TRUE"
           ELSE
              DISPLAY "OR FALSE"
           END-IF
           IF B-NOT B0
              DISPLAY "NOT TRUE"
           ELSE
              DISPLAY "NOT FALSE"
           END-IF
           IF B1 B-XOR B1
              DISPLAY "XOR TRUE"
           ELSE
              DISPLAY "XOR FALSE"
           END-IF
           STOP RUN.
