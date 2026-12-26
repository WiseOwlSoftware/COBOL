      *>--- conformance-case
      *> id: suppress_performed_from_the_procedure_of_another_group
      *> rules: [GR-14.9.45.4-1, 2014-GR-14.9.41.3-1,
      *>    2002-GR-14.8.41.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:14.9.45.4 GR1 (§2014:14.9.41.3 GR1, §2002:14.8.41.3
      *> GR1): "The SUPPRESS statement inhibits printing only for the
      *> report group named in the USE procedure within which the
      *> SUPPRESS statement appears."
      *> SUPPRESS stands in the USE procedure of DET-B. The one of
      *> DET-A performs it. A group whose printing is inhibited leaves
      *> LINE-COUNTER as it is (GR3 d); a printed one adds its line.
      *>   A 1   DET-A, SW = Y: its procedure performs SUPPRESS of
      *>         DET-B, so DET-A is printed, on line 1
      *>   B 2   DET-B, SW = N: printed
      *>   B 2   DET-B, SW = Y: its own procedure, inhibited
      *>   A 3   DET-A, SW = Y: printed again
      *> Fails with A 0 if SUPPRESS inhibits the group that is being
      *> processed; with B 1 if it inhibits the next DET-B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUPPOTH.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "SUPPOTHF".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  SW PIC X.
       01  LC PIC Z9.
       REPORT SECTION.
       RD  RPT PAGE LIMIT IS 60 LINES.
       01  DET-A TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(3) VALUE "AAA".
       01  DET-B TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(3) VALUE "BBB".
       PROCEDURE DIVISION.
       DECLARATIVES.
       USE-A SECTION.
           USE BEFORE REPORTING DET-A.
       USE-A-P.
           PERFORM USE-B.
       USE-B SECTION.
           USE BEFORE REPORTING DET-B.
       USE-B-P.
           IF SW = "Y"
               SUPPRESS PRINTING
           END-IF.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE "Y" TO SW
           GENERATE DET-A
           MOVE LINE-COUNTER OF RPT TO LC
           DISPLAY "A" LC
           MOVE "N" TO SW
           GENERATE DET-B
           MOVE LINE-COUNTER OF RPT TO LC
           DISPLAY "B" LC
           MOVE "Y" TO SW
           GENERATE DET-B
           MOVE LINE-COUNTER OF RPT TO LC
           DISPLAY "B" LC
           GENERATE DET-A
           MOVE LINE-COUNTER OF RPT TO LC
           DISPLAY "A" LC
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
