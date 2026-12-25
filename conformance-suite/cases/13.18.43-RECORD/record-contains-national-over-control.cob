      *>--- conformance-case
      *> id: record-contains-national-over-control
      *> rules: [GR-13.18.43.4-1, GR-13.18.43.4-3,
      *>    2014-GR-13.18.43.3-1, 2014-GR-13.18.43.3-3,
      *>    2002-GR-13.16.41.3-1, 2002-GR-13.16.41.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of record-contains-national-over: the record has
      *> four national characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A16RNC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT A ASSIGN TO "A16RNCA.DAT".
           SELECT F ASSIGN TO "A16RNCF.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  A.
       01  A-4 PIC N(4).
       01  NB CONSTANT AS BYTE-LENGTH OF A-4.
       FD  F RECORD CONTAINS NB CHARACTERS.
       01  F-R PIC N(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
