      *>--- conformance-case
      *> id: g85-relative-key-not-integer
      *> rules: [SR-12.4.5.13.3-2, 2014-SR-12.4.4.12.2-2,
      *>    2002-SR-12.3.4.13.2-2, 1985-SR-VIII.2.4.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: g85-relative-key-not-integer-control
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.13.3 SR2 - "Data-name-1 shall reference an
      *> unsigned integer data item whose description does not contain
      *> the picture symbol 'P'": WS-RK is unsigned and has a digit to
      *> the right of the decimal point.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P699LKNB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RLF ASSIGN TO "P699LKNB.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
<<             RELATIVE KEY IS WS-RK.
       DATA DIVISION.
       FILE SECTION.
       FD RLF.
       01 RL-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 WS-RK PIC 9(3)V9.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RLF
           CLOSE RLF
           STOP RUN.
