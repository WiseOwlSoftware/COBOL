      *>--- conformance-case
      *> id: 2002-GR-12_3_4_3-6
      *> rules: [2002-GR-12.3.4.3-6]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.3 GR6 (File control entry). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 pilot by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSEQORD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS REV.
       SPECIAL-NAMES.
           ALPHABET REV IS "C" "B" "A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "CSEQORD"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IKEY
               ALTERNATE RECORD KEY IS AKEY
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE.
       01  IREC.
           05 IKEY  PIC X(3).
           05 AKEY  PIC X(3).
       WORKING-STORAGE SECTION.
       01  FS       PIC XX.
       01  EOF      PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IFILE
           MOVE "CCC" TO IKEY MOVE "ZAA" TO AKEY WRITE IREC
           MOVE "AAA" TO IKEY MOVE "ZCC" TO AKEY WRITE IREC
           MOVE "BBB" TO IKEY MOVE "ZBB" TO AKEY WRITE IREC
           CLOSE IFILE
           OPEN INPUT IFILE
           PERFORM UNTIL EOF = "Y"
               READ IFILE NEXT RECORD
                   AT END MOVE "Y" TO EOF
                   NOT AT END DISPLAY "P " IKEY
               END-READ
           END-PERFORM
           MOVE "N" TO EOF
           MOVE LOW-VALUES TO AKEY
           START IFILE KEY IS NOT LESS THAN AKEY
           PERFORM UNTIL EOF = "Y"
               READ IFILE NEXT RECORD
                   AT END MOVE "Y" TO EOF
                   NOT AT END DISPLAY "A " AKEY
               END-READ
           END-PERFORM
           CLOSE IFILE
           STOP RUN.
