      *>--- conformance-case
      *> id: 2002-FMT-12_3_4_6_1
      *> rules: [2002-FMT-12.3.4.6.1,
      *>    2014-FMT-12.4.4.6.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.6.1 (COLLATING SEQUENCE clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR2: an alphanumeric collating sequence referenced
      *> by alphabet-name-1 applies to any record keys of class
      *> alphanumeric; what the text leaves to the implementor, which
      *> this test does not show: B.3: specifying a collating sequence
      *> for keys of an indexed file whose alphabet is defined 'with the
      *> LOCALE phrase or with literals is dependent on a processor that
      *> supports such alphabets for use with indexes'; MYSEQ is
      *> literals (WiseOwl COBOL's determination: docs/CONFORMANCE.md
      *> row 2002-DOC-B.3-27); by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLSEQ1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET STDSEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "IDXCOLSQ"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IKEY
               COLLATING SEQUENCE IS STDSEQ.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE.
       01  IREC.
           05  IKEY            PIC X.
           05  IDATA           PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-EOF              PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IFILE
           MOVE "B" TO IKEY
           MOVE "BBBB" TO IDATA
           WRITE IREC
           MOVE "A" TO IKEY
           MOVE "AAAA" TO IDATA
           WRITE IREC
           MOVE "1" TO IKEY
           MOVE "1111" TO IDATA
           WRITE IREC
           CLOSE IFILE
           OPEN INPUT IFILE
           PERFORM UNTIL WS-EOF = "Y"
               READ IFILE NEXT RECORD
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       DISPLAY IKEY
               END-READ
           END-PERFORM
           CLOSE IFILE
           STOP RUN.
