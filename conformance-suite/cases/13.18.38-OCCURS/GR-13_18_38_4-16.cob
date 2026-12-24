      *>--- conformance-case
      *> id: GR-13_18_38_4-16
      *> rules: [GR-13.18.38.4-16, GR-8.5.1.9.1-p3,
      *>    2014-GR-8.5.1.6.3-p3, 2014-GR-13.18.38.3-16]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.4 GR16 (OCCURS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNMIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL-A.
           05  ELEM-A  PIC X(2) OCCURS DYNAMIC CAPACITY IN CAP-A
                       FROM 3 TO 10.
       01  TBL-B.
           05  ELEM-B  PIC X(2) OCCURS DYNAMIC CAPACITY IN CAP-B
                       TO 10.
       01  OUT-A       PIC 99.
       01  OUT-B       PIC 99.
       01  OUT-A-E PIC Z9.
       01  OUT-B-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE CAP-A TO OUT-A
           MOVE CAP-B TO OUT-B
           MOVE OUT-A TO OUT-A-E
           DISPLAY "CAP-A=" OUT-A-E
           MOVE OUT-B TO OUT-B-E
           DISPLAY "CAP-B=" OUT-B-E
           STOP RUN.
