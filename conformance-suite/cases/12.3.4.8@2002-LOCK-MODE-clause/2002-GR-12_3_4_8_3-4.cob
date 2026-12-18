      *>--- conformance-case
      *> id: 2002-GR-12_3_4_8_3-4
      *> rules: [2002-GR-12.3.4.8.3-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.8.3 GR4 (LOCK MODE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCKW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT AFILE ASSIGN TO "LOCKW.DAT"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS AUTOMATIC
               SHARING WITH ALL OTHER
               FILE STATUS IS FS-A.
           SELECT BFILE ASSIGN TO "LOCKW.DAT"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS AUTOMATIC
               SHARING WITH ALL OTHER
               FILE STATUS IS FS-B.
       DATA DIVISION.
       FILE SECTION.
       FD  AFILE.
       01  AREC PIC X(5).
       FD  BFILE.
       01  BREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  FS-A PIC XX.
       01  FS-B PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT AFILE
           MOVE "AAAAA" TO AREC
           WRITE AREC
           CLOSE AFILE
           OPEN I-O AFILE
           OPEN I-O BFILE
           READ AFILE
           DISPLAY "A " FS-A
           READ BFILE
           DISPLAY "B " FS-B
           CLOSE BFILE
           CLOSE AFILE
           STOP RUN.
