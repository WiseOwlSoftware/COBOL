      *>--- conformance-case
      *> id: GR-13_18_60_4-26
      *> rules: [GR-13.18.60.4-26, 2014-SR-8.8.4.1.1-10,
      *>    2014-SR-8.8.4.1.1.2-5, 2014-GR-13.18.60.3-25,
      *>    GR-8.5.2.7-p1, GR-8.8.4.2.16-p1, 2014-FMT-13.18.60.1,
      *>    FMT-13.18.60.2, GR-8.8.4.2.1-11, 2014-GR-8.5.2.6-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.4 GR26 (USAGE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.60.4 GR26) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DBL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING X RETURNING R.
           COMPUTE R = X * 2
           GOBACK.
       END FUNCTION DBL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FPTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DBL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FP1 USAGE FUNCTION-POINTER TO DBL.
       01 FP2 USAGE FUNCTION-POINTER TO DBL.
       01  FN-DBL-E1 PIC X(4).
       PROCEDURE DIVISION.
           SET FP1 TO ADDRESS OF FUNCTION DBL
           IF FP1 = NULL
               DISPLAY "FP1 IS NULL"
           ELSE
               DISPLAY "FP1 NOT NULL"
           END-IF
           SET FP2 TO FP1
           IF FP1 = FP2
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           MOVE FUNCTION DBL (21) TO FN-DBL-E1
           DISPLAY FN-DBL-E1
           STOP RUN.
       END PROGRAM FPTEST.
