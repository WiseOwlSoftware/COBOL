      *>--- conformance-case
      *> id: next-group-past-footing-in-control-footing
      *> rules: [SR-13.18.37.3-6, 2014-SR-13.18.37.2-6,
      *>     2002-SR-13.16.35.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: next-group-past-footing-in-control-footing-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.37.3 SR6 b): "If the current report group is a
      *> body group, integer-1 shall lie between the FIRST DETAIL
      *> integer and the FOOTING integer, inclusive." The body group is
      *> a control footing, and 21 is past the FOOTING integer, 20. The
      *> detail has no NEXT GROUP clause. Fails if the check is made
      *> for a detail alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NGCFT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "ngcft.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  K PIC X VALUE "K".
       REPORT SECTION.
       RD  R1 CONTROL IS K PAGE LIMIT 30 LINES FIRST DETAIL 5
           FOOTING 20.
       01  DET TYPE DE.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       01  FTG TYPE CF K
<<         NEXT GROUP 21.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
