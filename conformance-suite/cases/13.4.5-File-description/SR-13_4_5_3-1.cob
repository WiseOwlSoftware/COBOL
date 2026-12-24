      *>--- conformance-case
      *> id: SR-13_4_5_3-1
      *> rules: [SR-13.4.5.3-1, 2014-SR-13.4.4.2-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The rule is §2014:13.4.4.2 SR1 at 2014.
      *> §2023:13.4.5.3 SR1 (File description entry). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WORK-FILE ASSIGN TO "FDTEST.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  WORK-FILE.
       01  WORK-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
           OPEN OUTPUT WORK-FILE
           MOVE "ALPHA" TO WORK-REC
           WRITE WORK-REC
           MOVE "BETA" TO WORK-REC
           WRITE WORK-REC
           CLOSE WORK-FILE
           OPEN INPUT WORK-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ WORK-FILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       DISPLAY FUNCTION TRIM(WORK-REC)
               END-READ
           END-PERFORM
           CLOSE WORK-FILE
           DISPLAY "DONE"
           STOP RUN.
