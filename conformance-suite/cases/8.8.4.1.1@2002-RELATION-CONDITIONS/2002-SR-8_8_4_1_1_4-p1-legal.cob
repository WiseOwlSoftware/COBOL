      *>--- conformance-case
      *> id: 2002-SR-8_8_4_1_1_4-p1-legal
      *> rules: [2002-SR-8.8.4.1.1.4-p1, 2014-SR-8.8.4.1.1.4-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.1.4 p1 (Relation conditions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELNUMAN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NUM-D    PIC 9(3) USAGE DISPLAY VALUE 123.
       01 ALPHA-X  PIC X(3) VALUE "123".
       01 ALPHA-Y  PIC X(3) VALUE "124".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF NUM-D = ALPHA-X
               DISPLAY "ITEM EQUAL"
           ELSE
               DISPLAY "ITEM NOT EQUAL"
           END-IF
           IF NUM-D = ALPHA-Y
               DISPLAY "ITEM2 EQUAL"
           ELSE
               DISPLAY "ITEM2 NOT EQUAL"
           END-IF
           IF 123 = ALPHA-X
               DISPLAY "LIT EQUAL"
           ELSE
               DISPLAY "LIT NOT EQUAL"
           END-IF
           STOP RUN.
