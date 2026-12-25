      *>--- conformance-case
      *> id: merge-giving-files-in-same-area
      *> rules: [1985-SR-XI.4.1.3-8]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: merge-using-files-in-same-area-control
      *>---
      *> §1985:XI.4.1.3 SR8: "No pair of file-names in a MERGE statement
      *> may be specified in the same SAME AREA, SAME SORT AREA, or SAME
      *> SORT-MERGE AREA clause."
      *> The pair is the two GIVING files, which may share a record area
      *> and no more. A compiler that exempts the GIVING files from
      *> every SAME clause accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MGSARG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT A ASSIGN TO "MGSARa.dat".
           SELECT B ASSIGN TO "MGSARb.dat".
           SELECT C ASSIGN TO "MGSARc.dat".
           SELECT D ASSIGN TO "MGSARd.dat".
           SELECT E ASSIGN TO "MGSARe.dat".
           SELECT SW ASSIGN TO "MGSAR.srt".
       I-O-CONTROL.
           SAME AREA FOR C D.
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
       FD  E.
       01  ER PIC 9(4).
       SD  SW.
       01  SR PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT A.
           CLOSE A.
           OPEN OUTPUT B.
           CLOSE B.
<<         MERGE SW ASCENDING KEY SR
               USING A B
               GIVING C D.
           DISPLAY "DONE".
           STOP RUN.
