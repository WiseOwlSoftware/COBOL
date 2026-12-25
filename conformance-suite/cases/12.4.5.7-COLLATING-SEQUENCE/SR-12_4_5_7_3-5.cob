      *>--- conformance-case
      *> id: SR-12_4_5_7_3-5
      *> rules: [SR-12.4.5.7.3-5, 2014-GR-12.4.4.6.3-6,
      *>    GR-12.4.5.7.4-6]
      *> accept: {from: 2014}
      *> requires: [A.3-41]
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.7.3 SR5 (COLLATING SEQUENCE clause). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSQKEY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV-ALPHA IS "C" "B" "A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO "CSQIX"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               COLLATING SEQUENCE OF IX-KEY IS REV-ALPHA.
       DATA DIVISION.
       FILE SECTION.
       FD IX-FILE.
       01 IX-REC.
          05 IX-KEY  PIC X.
          05 IX-DATA PIC X(3).
       WORKING-STORAGE SECTION.
       01 WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IX-FILE
           MOVE "A" TO IX-KEY
           MOVE "AAA" TO IX-DATA
           WRITE IX-REC
           MOVE "B" TO IX-KEY
           MOVE "BBB" TO IX-DATA
           WRITE IX-REC
           MOVE "C" TO IX-KEY
           MOVE "CCC" TO IX-DATA
           WRITE IX-REC
           CLOSE IX-FILE
           OPEN INPUT IX-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ IX-FILE NEXT RECORD
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       DISPLAY IX-KEY " " IX-DATA
               END-READ
           END-PERFORM
           CLOSE IX-FILE
           STOP RUN.
