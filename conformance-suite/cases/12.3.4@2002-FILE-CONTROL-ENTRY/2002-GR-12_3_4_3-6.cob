      *>--- conformance-case
      *> id: 2002-GR-12_3_4_3-6
      *> rules: [2002-GR-12.3.4.3-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.3 GR6 (File control entry). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS REV.
       SPECIAL-NAMES.
           ALPHABET REV IS "C" "B" "A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "CSEQIDX"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IKEY
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE.
       01  IREC.
           05 IKEY  PIC X(3).
           05 IDATA PIC X(5).
       WORKING-STORAGE SECTION.
       01  FS       PIC XX.
       01  EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IFILE
           MOVE "CCC" TO IKEY
           MOVE "THIRD" TO IDATA
           WRITE IREC INVALID KEY DISPLAY "WRITE ERROR" END-WRITE
           MOVE "AAA" TO IKEY
           MOVE "FIRST" TO IDATA
           WRITE IREC INVALID KEY DISPLAY "WRITE ERROR" END-WRITE
           MOVE "BBB" TO IKEY
           MOVE "SECND" TO IDATA
           WRITE IREC INVALID KEY DISPLAY "WRITE ERROR" END-WRITE
           CLOSE IFILE
           OPEN INPUT IFILE
           PERFORM UNTIL EOF-FLAG = "Y"
               READ IFILE NEXT RECORD
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END DISPLAY IKEY " " IDATA
               END-READ
           END-PERFORM
           CLOSE IFILE
           STOP RUN.
