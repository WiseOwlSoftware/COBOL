      *>--- conformance-case
      *> id: 2002-GR-9_1_1-p6
      *> rules: [2002-GR-9.1.1-p6, 2014-GR-9.1.1-p6]
      *> accept: [2002, 2014]
      *> requires: [A.3-27]
      *> source-format: fixed
      *>---
      *> §2002:9.1.1 p6 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSTEST2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ASC-ALPHA IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT CS-FILE ASSIGN TO "CSFILE2.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  CS-FILE
           CODE-SET IS ASC-ALPHA.
       01  CS-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT CS-FILE
           MOVE "abc DEF 12" TO CS-REC
           WRITE CS-REC
           CLOSE CS-FILE
           OPEN INPUT CS-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ CS-FILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       DISPLAY CS-REC
               END-READ
           END-PERFORM
           CLOSE CS-FILE
           STOP RUN.
