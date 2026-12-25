      *>--- conformance-case
      *> id: relative-key-in-the-second-record-control
      *> rules: [SR-12.4.5.13.3-3, 2014-SR-12.4.4.12.2-3,
      *>    2002-SR-12.3.4.13.2-3, 1985-SR-VIII.2.4.3-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of relative-key-in-the-second-record: the key is
      *> an item of the Working-Storage Section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RKREC2K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rkrec2.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS W-RK.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(8).
       01  F-REC-2.
           05  F-RK PIC 9(4).
           05  FILLER PIC X(4).
       WORKING-STORAGE SECTION.
       01  W-RK PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "CONTROL".
           STOP RUN.
