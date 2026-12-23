      *>--- conformance-case
      *> id: scope_8_6_2-p4
      *> rules: [GR-8.6.3-p8, GR-8.6.3-p1, GR-8.6.3-p4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.6.2 (Scope and life cycle of data). An output test:
      *> the DISPLAY lines of its .out are what the scope and
      *> persistence rules require of this program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERPX3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IF1 ASSIGN TO "IF1DAT".
           SELECT XF ASSIGN TO "XFDAT".
       DATA DIVISION.
       FILE SECTION.
       FD  IF1.
       01  IR PIC X(3).
       FD  XF IS EXTERNAL.
       01  XR PIC X(3).
       PROCEDURE DIVISION.
           MOVE "AAA" TO IR
           MOVE "AAA" TO XR
           CALL "INNERPX3"
           DISPLAY IR
           DISPLAY XR
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERPX3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IF1 ASSIGN TO "IF1DAT".
           SELECT XF ASSIGN TO "XFDAT".
       DATA DIVISION.
       FILE SECTION.
       FD  IF1.
       01  IR PIC X(3).
       FD  XF IS EXTERNAL.
       01  XR PIC X(3).
       PROCEDURE DIVISION.
           MOVE "BBB" TO IR
           MOVE "BBB" TO XR
           GOBACK.
       END PROGRAM INNERPX3.
       END PROGRAM OUTERPX3.
