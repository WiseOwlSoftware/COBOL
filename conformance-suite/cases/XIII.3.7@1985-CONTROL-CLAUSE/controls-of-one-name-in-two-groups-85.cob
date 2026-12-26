      *>--- conformance-case
      *> id: controls-of-one-name-in-two-groups-85
      *> rules: [1985-SR-XIII.3.7.3-2]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.7.3 SR2: "Each recurrence of data-name-1 must
      *> identify a different data item." K OF G1 and K OF G2 are one
      *> data-name with two qualifiers, for two items, so the CONTROL
      *> clause is legal. (A TYPE clause of 1985 cannot name either: its
      *> format has no qualifier. The breaks show in the footing of the
      *> minor control W-SUB.)
      *> Derivation: a change of either K presents the footing
      *> (§1985:XIII.3.20.4 GR6), whose USE procedure sees the prior
      *> values of the controls (GR13a): A1 at the change of K OF G2,
      *> A2 at the change of K OF G1; TERMINATE presents it again, B2.
      *> Fails if the names are compared without their qualifiers, or if
      *> one of the two is not a control of its own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7CTLNM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "P7CTLNM.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  G1.
           03  K PIC X VALUE "A".
       01  G2.
           03  K PIC X VALUE "1".
       01  W-SUB PIC X VALUE "S".
       REPORT SECTION.
       RD  R1 CONTROLS ARE K OF G1 K OF G2 W-SUB.
       01  D1 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC X SOURCE K OF G2.
       01  CF-SUB TYPE CONTROL FOOTING W-SUB LINE PLUS 1.
           03  COLUMN 1 PIC X SOURCE W-SUB.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SUB-S SECTION.
           USE BEFORE REPORTING CF-SUB.
       SUB-P.
           DISPLAY "FOOTING " K OF G1 K OF G2.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           DISPLAY "DETAIL A1".
           MOVE "2" TO K OF G2.
           GENERATE D1.
           DISPLAY "DETAIL A2".
           MOVE "B" TO K OF G1.
           GENERATE D1.
           DISPLAY "DETAIL B2".
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
