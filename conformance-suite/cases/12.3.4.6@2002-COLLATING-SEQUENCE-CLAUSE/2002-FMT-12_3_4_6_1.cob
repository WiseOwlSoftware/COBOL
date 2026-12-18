      *>--- conformance-case
      *> id: 2002-FMT-12_3_4_6_1
      *> rules: [2002-FMT-12.3.4.6.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.6.1 (COLLATING SEQUENCE clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLSEQ1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET MYSEQ IS "C" "B" "A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "IDXCOLSQ"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IKEY
               COLLATING SEQUENCE IS MYSEQ.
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
           MOVE "A" TO IKEY
           MOVE "AAAA" TO IDATA
           WRITE IREC
           MOVE "B" TO IKEY
           MOVE "BBBB" TO IDATA
           WRITE IREC
           MOVE "C" TO IKEY
           MOVE "CCCC" TO IDATA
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
