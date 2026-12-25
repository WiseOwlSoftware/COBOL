      *>--- conformance-case
      *> id: SR-13_4_5_3-4-report-file
      *> rules: [SR-13.4.5.3-4]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: SR-13_4_5_3-4-report-file-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.4.5.3 SR4 stands under FORMATS 1 AND 3, so it holds
      *> for a line sequential report file: "neither the BLOCK CONTAINS
      *> clause nor the RECORD CONTAINS clause shall be specified." The
      *> entry has a RECORD CONTAINS clause. Fails if format 1 alone is
      *> looked at.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FXC19.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT C ASSIGN TO "fxc19.txt"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
<<     FD  C REPORT IS RP RECORD CONTAINS 80 CHARACTERS.
       REPORT SECTION.
       RD  RP.
       01  DL TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X VALUE "K".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
