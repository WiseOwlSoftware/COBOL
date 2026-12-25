      *>--- conformance-case
      *> id: controls_of_one_name_in_two_groups
      *> rules: [SR-13.18.16.3-6, 2014-SR-13.18.16.2-6,
      *>    2002-SR-13.16.15.2-6]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.16.3 SR6 (§2014:13.18.16.2 SR6,
      *> §2002:13.16.15.2 SR6): "Data-name-1 shall be unique in any
      *> given CONTROL clause." K OF G1 and K OF G2 are two
      *> data-names, which their qualifiers tell apart, for two
      *> items. Each is a control of its own level: a change of the
      *> second prints its footing alone, a change of the first
      *> both, the minor one first. Fails if the names are compared
      *> without their qualifiers.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M109C02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "M109C02.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  G1.
           03  K PIC X.
       01  G2.
           03  K PIC X.
       REPORT SECTION.
       RD  R1 CONTROLS ARE K OF G1 K OF G2.
       01  D1 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC X SOURCE K OF G2.
       01  CF-MIN TYPE CONTROL FOOTING K OF G2 LINE PLUS 1.
           03  COLUMN 1 PIC X SOURCE K OF G2.
       01  CF-MAJ TYPE CONTROL FOOTING K OF G1 LINE PLUS 1.
           03  COLUMN 1 PIC X SOURCE K OF G1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       MIN-S SECTION.
           USE BEFORE REPORTING CF-MIN.
       MIN-P.
           DISPLAY "MINOR " K OF G1 K OF G2.
       MAJ-S SECTION.
           USE BEFORE REPORTING CF-MAJ.
       MAJ-P.
           DISPLAY "MAJOR " K OF G1 K OF G2.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT RPT
           INITIATE R1
           MOVE "A" TO K OF G1
           MOVE "1" TO K OF G2
           GENERATE D1
           DISPLAY "A1"
           MOVE "2" TO K OF G2
           GENERATE D1
           DISPLAY "A2"
           MOVE "B" TO K OF G1
           GENERATE D1
           DISPLAY "B2"
           TERMINATE R1
           CLOSE RPT
           STOP RUN.
