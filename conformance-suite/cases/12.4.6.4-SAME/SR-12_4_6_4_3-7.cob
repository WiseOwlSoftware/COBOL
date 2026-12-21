      *>--- conformance-case
      *> id: SR-12_4_6_4_3-7
      *> rules: [SR-12.4.6.4.3-7]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.6.4.3 SR7 (SAME clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:12.4.6.4.3 SR7) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMECL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "SAMEF1.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "SAMEF2.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT S1 ASSIGN TO "SAMES1.TMP".
       I-O-CONTROL.
           SAME AREA FOR F1 F2
           SAME RECORD AREA FOR F1 F2
           SAME SORT AREA FOR S1 F1 F2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(5).
       FD  F2.
       01  R2 PIC X(5).
       SD  S1.
       01  SR PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "ABCDE" TO R1
           DISPLAY R1
           WRITE R1
           CLOSE F1
           DISPLAY "DONE"
           STOP RUN.
