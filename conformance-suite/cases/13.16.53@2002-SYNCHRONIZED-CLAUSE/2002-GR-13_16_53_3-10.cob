      *>--- conformance-case
      *> id: 2002-GR-13_16_53_3-10
      *> rules: [GR-13.18.55.4-11, 2002-GR-13.16.53.3-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.53.3 GR10 (SYNCHRONIZED clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR10: Any rules for synchronization of the records
      *> of a file, as this affects the synchronization of elementary
      *> items, will be specified by the implementor; what the text
      *> leaves to the implementor, which this test does not show: GR10
      *> and GR8 leave the record layout to the implementor: 'will be
      *> specified by the implementor'; 'The effect of this clause is
      *> defined by the implementor'. Slack bytes and file format are
      *> open, so only acceptance and a value round-trip are portable
      *> (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.1-161); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
      *> §2023:13.18.55.4 GR11. Fails if the alignment of the record on
      *> the medium is another than that of the record area it is read
      *> into.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYNCF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "SYNCF.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC.
           05  F1-A    PIC X.
           05  F1-B    PIC S9(9) COMP SYNCHRONIZED.
           05  F1-C    PIC X(3).
       WORKING-STORAGE SECTION.
       01  W-B         PIC Z(8)9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "A" TO F1-A
           MOVE 123456789 TO F1-B
           MOVE "XYZ" TO F1-C
           WRITE F1-REC
           CLOSE F1
           OPEN INPUT F1
           READ F1
               AT END DISPLAY "EOF"
           END-READ
           DISPLAY F1-A
           MOVE F1-B TO W-B
           DISPLAY W-B
           DISPLAY F1-C
           CLOSE F1
           STOP RUN.
