      *>--- conformance-case
      *> id: 2002-GR-13_16_22_3-10
      *> rules: [2002-GR-13.16.22.3-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.22.3 GR10 (FORMAT clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR10: The implementor shall specify the
      *> representation produced as a result of processing the FORMAT
      *> clause. The test has no FORMAT clause, so its output does not
      *> show this rule; what the text leaves to the implementor, which
      *> this test does not show: GR10: 'The implementor shall specify
      *> the representation produced as a result of processing the
      *> FORMAT clause ... may be the same as internal representation.'
      *> This leaves the file's external bytes open. GR11 round-trip is
      *> 'except for exclusions specified by the implementor' (WiseOwl
      *> COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.1-64); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FMTCLS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "FMTTEST.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE
           FORMAT CHARACTER DATA.
       01  OUT-REC              PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-REC               PIC X(10) VALUE "ABC 123".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT OUT-FILE
           WRITE OUT-REC FROM WS-REC
           CLOSE OUT-FILE
           DISPLAY "FORMAT ACCEPTED"
           DISPLAY "[" WS-REC "]"
           STOP RUN.
