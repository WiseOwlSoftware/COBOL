      *>--- conformance-case
      *> id: SR-12_4_5_7_3-7
      *> rules: [SR-12.4.5.7.3-7]
      *> accept: {from: 2023}
      *> requires: [A.3-41]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.5.7.3 SR7 (COLLATING SEQUENCE clause). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV-ALPHA FOR ALPHANUMERIC IS "C" "B" "A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "CSEQIDX"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IKEY
               COLLATING SEQUENCE OF IKEY IS REV-ALPHA.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE.
       01  IREC.
           05 IKEY   PIC X.
           05 IDATA  PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-EOF    PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IFILE
           MOVE "A" TO IKEY
           MOVE "REC-A" TO IDATA
           WRITE IREC INVALID KEY DISPLAY "BAD WRITE A" END-WRITE
           MOVE "B" TO IKEY
           MOVE "REC-B" TO IDATA
           WRITE IREC INVALID KEY DISPLAY "BAD WRITE B" END-WRITE
           MOVE "C" TO IKEY
           MOVE "REC-C" TO IDATA
           WRITE IREC INVALID KEY DISPLAY "BAD WRITE C" END-WRITE
           CLOSE IFILE
           OPEN INPUT IFILE
           PERFORM UNTIL WS-EOF = "Y"
               READ IFILE NEXT RECORD
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY IDATA
               END-READ
           END-PERFORM
           CLOSE IFILE
           STOP RUN.
