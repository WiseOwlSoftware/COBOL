      *>--- conformance-case
      *> id: SR-13_18_52_3-3
      *> rules: [SR-13.18.52.3-3]
      *> accept: {from: 2023}
      *> requires: [A.3-27]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.52.3 SR3 (SIGN clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSSIGN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALPH-STD IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT CS-FILE ASSIGN TO "CSFILE"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  CS-FILE
           CODE-SET IS ALPH-STD.
       01  CS-REC.
           05 CS-NUM1 PIC S9(4) SIGN IS LEADING SEPARATE.
           05 CS-NUM2 PIC S9(4) SIGN IS TRAILING SEPARATE.
           05 CS-TXT  PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-DISP PIC -9999.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT CS-FILE
           MOVE -1234 TO CS-NUM1
           MOVE 56 TO CS-NUM2
           MOVE "ABCD" TO CS-TXT
           WRITE CS-REC
           CLOSE CS-FILE
           MOVE SPACES TO CS-REC
           OPEN INPUT CS-FILE
           READ CS-FILE
               AT END DISPLAY "NO RECORD"
           END-READ
           CLOSE CS-FILE
           DISPLAY CS-REC
           MOVE CS-NUM1 TO WS-DISP
           DISPLAY WS-DISP
           ADD CS-NUM1 TO CS-NUM2
           MOVE CS-NUM2 TO WS-DISP
           DISPLAY WS-DISP
           STOP RUN.
