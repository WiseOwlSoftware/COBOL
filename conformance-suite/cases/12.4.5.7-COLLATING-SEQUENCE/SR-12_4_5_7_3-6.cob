      *>--- conformance-case
      *> id: SR-12_4_5_7_3-6
      *> rules: [SR-12.4.5.7.3-6, 2014-SR-12.4.4.6.2-6]
      *> accept: {from: 2014}
      *> requires: [A.3-41]
      *> source-format: fixed
      *>---
      *> The rule is §2014:12.4.4.6.2 SR6 at 2014.
      *> §2023:12.4.5.7.3 SR6 (COLLATING SEQUENCE clause). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the WEAK drafts (checked against the 2023 text,
      *> §2023:12.4.5.7.4 GR6) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLLKEY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV-ALPHA IS "C" "B" "A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXFILE ASSIGN TO "COLLKEY.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS REC-KEY OF IX-REC
               COLLATING SEQUENCE OF REC-KEY OF IX-REC
                   IS REV-ALPHA.
       DATA DIVISION.
       FILE SECTION.
       FD  IXFILE.
       01  IX-REC.
           05 REC-KEY   PIC X.
           05 REC-DATA  PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-EOF       PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IXFILE
           MOVE "A" TO REC-KEY
           MOVE "RECA" TO REC-DATA
           WRITE IX-REC
           MOVE "C" TO REC-KEY
           MOVE "RECC" TO REC-DATA
           WRITE IX-REC
           CLOSE IXFILE
           OPEN INPUT IXFILE
           PERFORM UNTIL WS-EOF = "Y"
               READ IXFILE NEXT RECORD
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY REC-DATA
               END-READ
           END-PERFORM
           CLOSE IXFILE
           STOP RUN.
