      *>--- conformance-case
      *> id: pb1299-control-heading-final-and-omitted
      *> rules: [2002-SR-13.16.55.2-14, 2014-SR-13.18.57.2-14,
      *>    SR-13.18.57.3-14]
      *> flag: {kind: syntax, at: {from: 2002}, conflict: "the two
      *>    CONTROL HEADING groups for FINAL"}
      *> control: pb1299-control-heading-final-footing-omitted
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> kb/Work PB1299. §2023:13.18.57.3 SR14: "At most one CONTROL HEADING
      *> and at most one CONTROL FOOTING may be defined for each control data
      *> item or FINAL of the CONTROL clause for any given report."
      *> The CONTROL clause has the one operand FINAL, so the operand of G2
      *> may be left out (SR11) and stands for FINAL: G1 and G2 are two
      *> CONTROL HEADING groups of one level. Fails if the operands are
      *> compared as they are written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1299CHFO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "PB1299CHFO.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WK PIC 9 VALUE 1.
       01  TB.
           05  TE PIC 9 OCCURS 9 VALUE 1.
       REPORT SECTION.
       RD  R1 CONTROL IS FINAL PAGE LIMIT 10 LINES HEADING 1 FIRST
           DETAIL 4 FOOTING 8.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE 'A'.
<<     01  G1 TYPE CH FINAL LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE '1'.
<<     01  G2 TYPE CH LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE '2'.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           DISPLAY "OK".
           STOP RUN.
