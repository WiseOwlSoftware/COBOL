      *>--- conformance-case
      *> id: 2002-GR-13_16_13_3-5
      *> rules: [2002-GR-13.16.13.3-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.13.3 GR5 (CODE-SET clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR5: formatting first, then code-set conversion on
      *> output; code-set conversion first, then formatting on input.
      *> Only the bytes on the storage medium show this order; what the
      *> text leaves to the implementor, which this test does not show:
      *> B.3 item 11: 'The CODE-SET clause is dependent upon a device
      *> capable of supporting the specified code.' The medium bytes,
      *> where GR5's order lives, are processor-dependent; a round trip
      *> gives back the same data in either order (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.3-11); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSFMT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ASC IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT CS-FILE ASSIGN TO "CSFILE"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  CS-FILE
           FORMAT CHARACTER DATA
           CODE-SET IS ASC.
       01  CS-REC.
           05 CS-A PIC X(5).
           05 CS-N PIC 9(3).
       WORKING-STORAGE SECTION.
       01  WS-SUM PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT CS-FILE
           MOVE "HELLO" TO CS-A
           MOVE 123 TO CS-N
           WRITE CS-REC
           CLOSE CS-FILE
           OPEN INPUT CS-FILE
           READ CS-FILE
               AT END DISPLAY "EOF"
           END-READ
           DISPLAY CS-A
           ADD 1 TO CS-N GIVING WS-SUM
           DISPLAY WS-SUM
           CLOSE CS-FILE
           STOP RUN.
