      *>--- conformance-case
      *> id: 2002-GR-13_16_13_3-2
      *> rules: [2002-GR-13.16.13.3-2]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.13.3 GR2 (CODE-SET clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR2: the coded character set used to represent
      *> alphanumeric data on the storage medium is the one referenced
      *> by alphabet-name-1; GR7: otherwise the native character set is
      *> assumed; what the text leaves to the implementor, which this
      *> test does not show: The medium encoding can be seen only
      *> against the native character set, which the implementor chooses
      *> (ASCII, EBCDIC, ...); CODE-SET 'is dependent upon a device
      *> capable of supporting the specified code'. Only a CODE-SET
      *> round trip is portable (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-11); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A1 IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "CSFILE"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
           SELECT IN-FILE ASSIGN TO "CSFILE"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE
           CODE-SET IS A1.
       01  OUT-REC         PIC X(10).
       FD  IN-FILE
           CODE-SET IS A1.
       01  IN-REC          PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT         PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT OUT-FILE
           DISPLAY "OPEN OUT " WS-STAT
           MOVE "HELLO 123" TO OUT-REC
           WRITE OUT-REC
           CLOSE OUT-FILE
           OPEN INPUT IN-FILE
           DISPLAY "OPEN IN " WS-STAT
           READ IN-FILE
               AT END DISPLAY "EOF"
           END-READ
           DISPLAY "REC=" IN-REC "|"
           CLOSE IN-FILE
           STOP RUN.
