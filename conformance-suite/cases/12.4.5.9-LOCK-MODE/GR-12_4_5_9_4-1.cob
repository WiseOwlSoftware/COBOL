      *>--- conformance-case
      *> id: GR-12_4_5_9_4-1
      *> rules: [GR-12.4.5.9.4-1, SR-8.10-T2.23]
      *> accept: {from: 2023}
      *> requires: [A.3-32, A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.9.4 GR1 (LOCK MODE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:14.9.27.3 SR8) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCKNO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "LOCKNO.DAT"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH READ ONLY
               FILE STATUS IS FS1.
           SELECT F2 ASSIGN TO "LOCKNO.DAT"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER
               FILE STATUS IS FS2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(4).
       FD  F2.
       01  R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS1 PIC XX.
       01  FS2 PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "AAAA" TO R1
           WRITE R1
           MOVE "BBBB" TO R1
           WRITE R1
           CLOSE F1
           OPEN I-O F1
           DISPLAY "OPEN1 " FS1
           OPEN INPUT F2
           DISPLAY "OPEN2 " FS2
           READ F1
           DISPLAY "READ1 " FS1 " " R1
           READ F2
           DISPLAY "READ2 " FS2 " " R2
           CLOSE F1
           CLOSE F2
           STOP RUN.
