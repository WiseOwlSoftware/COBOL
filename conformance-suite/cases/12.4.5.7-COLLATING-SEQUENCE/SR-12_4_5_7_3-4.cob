      *>--- conformance-case
      *> id: SR-12_4_5_7_3-4
      *> rules: [SR-12.4.5.7.3-4]
      *> accept: {from: 2023}
      *> requires: [A.3-41]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.5.7.3 SR4 (COLLATING SEQUENCE clause). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV-AB IS "B" "A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "CSEQIDX"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IKEY
               COLLATING SEQUENCE OF IKEY IS REV-AB
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE.
       01  IREC.
           05 IKEY  PIC X.
           05 IDATA PIC X(5).
       WORKING-STORAGE SECTION.
       01  FS       PIC XX.
       01  EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
           OPEN OUTPUT IFILE
           MOVE "C" TO IKEY
           MOVE "CHARL" TO IDATA
           WRITE IREC
           MOVE "A" TO IKEY
           MOVE "ALPHA" TO IDATA
           WRITE IREC
           MOVE "B" TO IKEY
           MOVE "BRAVO" TO IDATA
           WRITE IREC
           CLOSE IFILE
           OPEN INPUT IFILE
           PERFORM UNTIL EOF-FLAG = "Y"
               READ IFILE NEXT RECORD
                   AT END
                       MOVE "Y" TO EOF-FLAG
                   NOT AT END
                       DISPLAY IDATA
               END-READ
           END-PERFORM
           CLOSE IFILE
           STOP RUN.
