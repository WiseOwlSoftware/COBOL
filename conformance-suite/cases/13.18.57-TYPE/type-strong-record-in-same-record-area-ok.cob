      *>--- conformance-case
      *> id: type-strong-record-in-same-record-area-ok
      *> rules: [SR-13.18.57.3-4, 2014-SR-13.18.57.2-4,
      *>    2002-SR-13.16.55.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of type-strong-record-in-same-record-area: the
      *> same program without the SAME clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYSTRSRC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "TYSTRSRC1.DAT".
           SELECT F2 ASSIGN TO "TYSTRSRC2.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(4).
       FD  F2.
       01  R2 TYPE ST.
       WORKING-STORAGE SECTION.
       01  ST TYPEDEF STRONG.
           05  ST-A PIC X(2).
           05  ST-B PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
