      *>--- conformance-case
      *> id: 2002-SR-12_3_4_6_2-4
      *> rules: [2002-SR-12.3.4.6.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.6.2 SR4 (COLLATING SEQUENCE clause). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: SR4: data-name-1 shall be a name specified as
      *> the data-name in a RECORD KEY clause; GR6: alphabet-name-3
      *> applies to record keys identified by data-name-1; what the text
      *> leaves to the implementor, which this test does not show: B.3
      *> 27: specifying a collating sequence for keys of an indexed file
      *> where the alphabet is 'defined ... with the LOCALE phrase or
      *> with literals is dependent on a processor that supports such
      *> alphabets for use with indexes' (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-27); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET STD-ALPHA IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "CSEQIDX"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IDX-KEY
               COLLATING SEQUENCE OF IDX-KEY IS STD-ALPHA.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  IDX-REC.
           05  IDX-KEY  PIC X.
           05  IDX-DATA PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE
           MOVE "B" TO IDX-KEY
           MOVE "BBBB" TO IDX-DATA
           WRITE IDX-REC
           MOVE "1" TO IDX-KEY
           MOVE "1111" TO IDX-DATA
           WRITE IDX-REC
           MOVE "A" TO IDX-KEY
           MOVE "AAAA" TO IDX-DATA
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
           DISPLAY "DONE"
           STOP RUN.
