      *>--- conformance-case
      *> id: 2002-GR-9_1_12_6-5
      *> rules: [2002-GR-9.1.12.6-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.12.6 GR5 (I-O status). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOS45.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A1 IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TF ASSIGN TO "IOS45DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  TF
           CODE-SET IS A1.
       01  TF-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT TF
           MOVE "ABC" TO TF-REC
           WRITE TF-REC
           DISPLAY "WRITE " WS-ST
           CLOSE TF
           OPEN INPUT TF
           READ TF
           DISPLAY "READ " WS-ST
           IF WS-ST = "45"
               DISPLAY "STATUS 45"
           ELSE
               DISPLAY "NOT 45"
           END-IF
           DISPLAY TF-REC
           CLOSE TF
           STOP RUN.
