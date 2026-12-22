      *>--- conformance-case
      *> id: FMT-13_5_2
      *> rules: [FMT-13.5.2, 2014-FMT-13.5.1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.5.2 (Working-storage section). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WSTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  CNT PIC 9(2) VALUE 7.
       01  LIM CONSTANT AS 12.
       01  CODE-T TYPEDEF PIC X(3).
       01  REC.
           05 F1 PIC X(3) VALUE "ABC".
           05 F2 TYPE CODE-T.
       77  N2 PIC 9(2) VALUE 3.
       01  CNT-E PIC Z9.
       01  N2-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE "XYZ" TO F2
           MOVE CNT TO CNT-E
           DISPLAY CNT-E
           DISPLAY REC
           COMPUTE N2 = LIM + N2
           MOVE N2 TO N2-E
           DISPLAY N2-E
           STOP RUN.
