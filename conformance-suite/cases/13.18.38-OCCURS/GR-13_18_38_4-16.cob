      *>--- conformance-case
      *> id: GR-13_18_38_4-16
      *> rules: [GR-13.18.38.4-16]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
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
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE CAP-A TO OUT-A
           MOVE CAP-B TO OUT-B
           DISPLAY "CAP-A=" OUT-A
           DISPLAY "CAP-B=" OUT-B
           STOP RUN.
