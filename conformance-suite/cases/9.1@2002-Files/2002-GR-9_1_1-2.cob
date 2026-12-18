      *>--- conformance-case
      *> id: 2002-GR-9_1_1-2
      *> rules: [2002-GR-9.1.1-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.1 GR2 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FILEID.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WORK-FILE ASSIGN TO "FILEIDT1"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  WORK-FILE.
       01  WORK-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT WORK-FILE
           MOVE "ALPHA" TO WORK-REC
           WRITE WORK-REC
           MOVE "OMEGA" TO WORK-REC
           WRITE WORK-REC
           CLOSE WORK-FILE
           OPEN INPUT WORK-FILE
           READ WORK-FILE
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY WORK-REC
           END-READ
           READ WORK-FILE
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY WORK-REC
           END-READ
           READ WORK-FILE
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY WORK-REC
           END-READ
           CLOSE WORK-FILE
           STOP RUN.
