      *>--- conformance-case
      *> id: pb7880_comp1_under_float_short_group
      *> rules: [SR-13.18.60.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7880 - ISO 2023:13.18.60.3 SR2 (2014:13.18.60.2 SR2,
      *> 2002:13.16.58.2 SR2): a USAGE clause of a group may be written
      *> again for a subordinate, "but the same usage shall be specified
      *> in both entries".
      *> COMP-1 and COMP-2 are WiseOwl COBOL's spellings of FLOAT-SHORT and
      *> FLOAT-LONG, so each is its group's usage here, in both orders.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7880C1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G USAGE COMP-1.
           05  A USAGE FLOAT-SHORT.
       01  H USAGE FLOAT-LONG.
           05  B USAGE COMP-2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1.5 TO A
           MOVE 2.25 TO B
           IF A = 1.5 AND B = 2.25 DISPLAY "SAME USAGE" END-IF
           STOP RUN.
