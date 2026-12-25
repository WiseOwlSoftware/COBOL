      *>--- conformance-case
      *> id: sd-without-a-record-description-ok
      *> rules: [2002-SR-13.3.5.2-2, 2014-SR-13.4.5.2-2, SR-13.4.6.3-2,
      *>    1985-SR-XI.3.2.3-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of sd-without-a-record-description:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SDNOREC-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "SDNOREC-C.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  F RECORD CONTAINS 10 CHARACTERS.
       01  F-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  W PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
