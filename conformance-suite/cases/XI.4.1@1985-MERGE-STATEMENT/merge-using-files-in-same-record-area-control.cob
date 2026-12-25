      *>--- conformance-case
      *> id: merge-using-files-in-same-record-area-control
      *> rules: [1985-SR-XI.4.1.3-8]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> merge-using-files-in-same-record-area:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MGSRA-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT A ASSIGN TO "MGSRAa.dat".
           SELECT B ASSIGN TO "MGSRAb.dat".
           SELECT C ASSIGN TO "MGSRAc.dat".
           SELECT D ASSIGN TO "MGSRAd.dat".
           SELECT SW ASSIGN TO "MGSRA.srt".
       I-O-CONTROL.
           SAME RECORD AREA FOR C D.
       DATA DIVISION.
       FILE SECTION.
       FD  A.
       01  AR PIC 9(4).
       FD  B.
       01  BR PIC 9(4).
       FD  C.
       01  CR PIC 9(4).
       FD  D.
       01  DR PIC 9(4).
       SD  SW.
       01  SR PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT A.
           CLOSE A.
           OPEN OUTPUT B.
           CLOSE B.
           MERGE SW ASCENDING KEY SR
               USING A B
               GIVING C.
           DISPLAY "DONE".
           STOP RUN.
