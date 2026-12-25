      *>--- conformance-case
      *> id: 2002-SR-12_3_4_6_2-2
      *> rules: [2002-SR-12.3.4.6.2-2, 2014-SR-12.4.4.6.2-2,
      *>    SR-12.4.5.7.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-12_3_4_6_2-2-control
      *> requires: [A.3-41]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.6.2 SR2 (COLLATING SEQUENCE clause). A refusal:
      *> the rule forbids line 12 of the program below, and WiseOwl
      *> refuses it at 2002 with COBOL1583 there; a compiler that
      *> accepts it fails. Placed from written and run by inventory-2002
      *> pilot by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLSR2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV IS "Z" "Y" "X".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "COLSR2.DAT"
               ORGANIZATION IS INDEXED
               RECORD KEY IS IX-KEY
<<             COLLATING SEQUENCE FOR NATIONAL IS REV.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF.
       01  IX-REC.
           05  IX-KEY  PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
