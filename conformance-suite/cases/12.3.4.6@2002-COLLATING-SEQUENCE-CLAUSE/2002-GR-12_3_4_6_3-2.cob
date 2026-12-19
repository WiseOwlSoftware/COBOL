      *>--- conformance-case
      *> id: 2002-GR-12_3_4_6_3-2
      *> rules: [2002-GR-12.3.4.6.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.6.3 GR2 (COLLATING SEQUENCE clause). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: GR2: an alphanumeric collating sequence
      *> referenced by alphabet-name-1 applies to any record keys of
      *> class alphanumeric ... not specified in a key-level format;
      *> what the text leaves to the implementor, which this test does
      *> not show: B.3 item 27: specifying a collating sequence for
      *> indexed-file keys whose alphabet is 'defined ... with literals
      *> is dependent on a processor that supports such alphabets for
      *> use with indexes'. Support for BA-ORDER is left open (WiseOwl
      *> COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-27); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSEQKEY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET STD-ORDER IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "CSEQIDX"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IDX-KEY
               COLLATING SEQUENCE IS STD-ORDER.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  IDX-REC.
           05  IDX-KEY  PIC X.
           05  IDX-DATA PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE
           MOVE "A" TO IDX-KEY
           MOVE "ONE" TO IDX-DATA
           WRITE IDX-REC
           MOVE "1" TO IDX-KEY
           MOVE "TWO" TO IDX-DATA
           WRITE IDX-REC
           CLOSE IDX-FILE
           OPEN INPUT IDX-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ IDX-FILE NEXT RECORD
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       DISPLAY IDX-KEY " " IDX-DATA
               END-READ
           END-PERFORM
           CLOSE IDX-FILE
           STOP RUN.
