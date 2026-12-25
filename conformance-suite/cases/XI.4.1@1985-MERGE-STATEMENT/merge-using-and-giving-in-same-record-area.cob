      *>--- conformance-case
      *> id: merge-using-and-giving-in-same-record-area
      *> rules: [1985-SR-XI.4.1.3-8]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: merge-using-files-in-same-record-area-control
      *>---
      *> §1985:XI.4.1.3 SR8: "The only file-names in a MERGE statement
      *> that can be specified in the same SAME RECORD AREA clause are
      *> those associated with the GIVING phrase." A is a USING file
      *> and C the GIVING file. A compiler that refuses the clause for
      *> two USING files alone accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MGSRAG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT A ASSIGN TO "MGSRAa.dat".
           SELECT B ASSIGN TO "MGSRAb.dat".
           SELECT C ASSIGN TO "MGSRAc.dat".
           SELECT D ASSIGN TO "MGSRAd.dat".
           SELECT SW ASSIGN TO "MGSRA.srt".
       I-O-CONTROL.
           SAME RECORD AREA FOR A C.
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
<<         MERGE SW ASCENDING KEY SR
               USING A B
               GIVING C.
           DISPLAY "DONE".
           STOP RUN.
