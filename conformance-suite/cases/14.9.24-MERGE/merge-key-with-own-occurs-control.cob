      *>--- conformance-case
      *> id: merge-key-with-own-occurs-control
      *> rules: [2014-SR-14.9.23.2-4, SR-14.9.24.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> merge-key-with-own-occurs:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGOWN-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "mrgown.srt".
           SELECT F1 ASSIGN TO "mrgown1.dat".
           SELECT F2 ASSIGN TO "mrgown2.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05 SV PIC 9(6).
           05 SK PIC 9 OCCURS 2 TIMES.
       FD  F1.
       01  R1 PIC X(8).
       FD  F2.
       01  R2 PIC X(8).
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
           MERGE SW ASCENDING KEY SV USING F1 F2
               OUTPUT PROCEDURE IS OUT-SEC.
           DISPLAY "DONE".
           STOP RUN.
       OUT-SEC SECTION.
       OUT-PARA.
           RETURN SW AT END DISPLAY "NO RECORD".
