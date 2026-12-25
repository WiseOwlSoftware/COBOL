      *>--- conformance-case
      *> id: merge-using-files-in-same-area-control
      *> rules: [1985-SR-XI.4.1.3-8]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> merge-using-files-in-same-area:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MGSAR-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT A ASSIGN TO "MGSARa.dat".
           SELECT B ASSIGN TO "MGSARb.dat".
           SELECT C ASSIGN TO "MGSARc.dat".
           SELECT D ASSIGN TO "MGSARd.dat".
           SELECT SW ASSIGN TO "MGSAR.srt".
       I-O-CONTROL.
           SAME AREA FOR A D.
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
