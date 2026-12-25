      *>--- conformance-case
      *> id: 2002-SR-12_3_4_6_2-5-control
      *> rules: [2002-SR-12.3.4.6.2-5, 2014-SR-12.4.4.6.2-5,
      *>    SR-12.4.5.7.3-5]
      *> accept: {from: 2002}
      *> requires: [A.3-40, A.3-41]
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-12_3_4_6_2-5:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR5NEGK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV IS "ZYXWVUTSRQPONMLKJIHGFEDCBA".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "SR5NEGF.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS FK SOURCE IS F1 F2
               COLLATING SEQUENCE OF FK IS REV.
           SELECT G ASSIGN TO "SR5NEGG.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS GK SOURCE IS G1 G2.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FR.
          05 F1 PIC X.
          05 F2 PIC X.
       FD G.
       01 GR.
          05 G1 PIC X.
          05 G2 PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
