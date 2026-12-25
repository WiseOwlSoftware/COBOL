      *>--- conformance-case
      *> id: c13r-type-level-77-group-flagged
      *> rules: [2002-SR-13.16.55.2-7, 2014-SR-13.18.57.2-7,
      *>     SR-13.18.57.3-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13r-type-clause-legal
      *> source-format: fixed
      *>---
      *> §2023:13.18.57.3 SR7 "If the subject of the entry is a level 77
      *> item, type-name-1 shall be an elementary item."
      *> V77 is a level 77 item and T is a group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RTY77.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c13rtyp.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-OTHER PIC X(4).
       01  F-TYPED TYPE T.
       WORKING-STORAGE SECTION.
       01  T TYPEDEF.
           05 T-A PIC X(2).
           05 T-B PIC X(2).
       01  ET TYPEDEF PIC X(3).
       01  ST TYPEDEF STRONG.
           05 ST-A PIC X(2).
           05 ST-B PIC X(2).
       01  OUTER TYPEDEF STRONG.
           05 INNER-S TYPE ST.
       01  PLAIN-X PIC X(2).
       01  W-T TYPEDEF.
           05 W-A PIC X(2).
           05 W-B SAME AS PLAIN-X.
       01  REC.
           05 R-G.
              10 R-X TYPE W-T.
       01  SG.
           05 G-A TYPE T.
           05 G-B PIC X.
       01  EG.
           05 G-C TYPE ET.
           05 G-D PIC X.
       01  RW TYPE T.
       66  RW-R RENAMES T-A OF RW.
       01  OW TYPE T.
       66  OW-R RENAMES T-B OF OW.
       01  S1 TYPE ST.
       01  R2 PIC X(4).
       01  LV.
           05 L-S TYPE T.
<<     77  V77 TYPE T.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
