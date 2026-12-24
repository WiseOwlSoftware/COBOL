      *>--- conformance-case
      *> id: 2002-FMT-14_8_46_1
      *> rules: [2002-FMT-14.8.46.1, 2014-FMT-14.9.46.1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:14.8.46.1 (VALIDATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-A.
          05 FLD-NUM   PIC 9(3) VALUE 123.
          05 FLD-ALPHA PIC X(3) VALUE "ABC".
       01 REC-B.
          05 FLD-TWO   PIC 9(2) VALUE 45.
       01  FLD-NUM-E PIC ZZ9.
       01  FLD-TWO-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           VALIDATE REC-A REC-B
           MOVE FLD-NUM TO FLD-NUM-E
           DISPLAY FLD-NUM-E
           DISPLAY FLD-ALPHA
           MOVE FLD-TWO TO FLD-TWO-E
           DISPLAY FLD-TWO-E
           DISPLAY "DONE"
           STOP RUN.
