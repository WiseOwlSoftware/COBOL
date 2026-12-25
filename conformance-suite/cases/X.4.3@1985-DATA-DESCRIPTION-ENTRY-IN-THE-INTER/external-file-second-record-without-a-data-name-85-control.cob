      *>--- conformance-case
      *> id: external-file-second-record-without-a-data-name-85-control
      *> rules: [1985-SR-X.4.3.3-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> external-file-second-record-without-a-data-name-85: both record
      *> descriptions have a data-name (§1985:X.4.3.3 SR5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M609XRC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "m609xrc.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F1 IS EXTERNAL.
       01  F1-REC PIC X(10).
       01  F1-REC-2 PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
