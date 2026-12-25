      *>--- conformance-case
      *> id: g2fst02-status-item-in-cd-record-control
      *> rules: [2002-SR-12.3.4.7.2-2, 1985-SR-VII.2.5.3-2]
      *> accept: [85, 2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> The control of g2fst02-status-item-in-cd-record:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2FST02K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "G2FST02-ABSENT.DAT"
               FILE STATUS IS CFS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1          PIC X(4).
       WORKING-STORAGE SECTION.
       01  CFS PIC XX.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 CFSX     PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1.
           DISPLAY "CFS=" CFS.
           STOP RUN.
