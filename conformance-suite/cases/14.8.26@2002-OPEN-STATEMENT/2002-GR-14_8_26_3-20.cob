      *>--- conformance-case
      *> id: 2002-GR-14_8_26_3-20
      *> rules: [2002-GR-14.8.26.3-20]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.26.3 GR20 (OPEN statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHRTEST2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "SHRTST2.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  SFILE.
       01  SREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SHARING WITH ALL OTHER SFILE
           DISPLAY "OPEN-OUT " FS
           MOVE "WORLD" TO SREC
           WRITE SREC
           CLOSE SFILE
           OPEN INPUT SHARING WITH NO OTHER SFILE
           DISPLAY "OPEN-IN " FS
           READ SFILE
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY "REC " SREC
           END-READ
           CLOSE SFILE
           STOP RUN.
