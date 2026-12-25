      *>--- conformance-case
      *> id: SR-13_18_27_3-2
      *> rules: [SR-13.18.27.3-2, 2014-SR-13.18.27.2-2,
      *>    1985-SR-X.4.6.3-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:13.18.27.3 SR2 (GLOBAL clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:12.4.6.4.4 GR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRAOUT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FILE-A ASSIGN TO "SRAFA.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FILE-B ASSIGN TO "SRAFB.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FILE-C ASSIGN TO "SRAFC.DAT"
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           SAME RECORD AREA FOR FILE-A FILE-B.
       DATA DIVISION.
       FILE SECTION.
       FD  FILE-A.
       01  REC-A          PIC X(10).
       FD  FILE-B.
       01  REC-B          PIC X(10).
       FD  FILE-C IS GLOBAL.
       01  REC-C          PIC X(9).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FILE-A FILE-B FILE-C
           MOVE "ABCDEFGHIJ" TO REC-A
           DISPLAY REC-B
           MOVE "GLOBALREC" TO REC-C
           CALL "SRAIN"
           CLOSE FILE-A FILE-B FILE-C
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRAIN.
       PROCEDURE DIVISION.
       IN-PARA.
           DISPLAY REC-C
           EXIT PROGRAM.
       END PROGRAM SRAIN.
       END PROGRAM SRAOUT.
