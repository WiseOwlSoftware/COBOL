      *>--- conformance-case
      *> id: c13r-type-same-as-ancestor-flagged
      *> rules: [2002-SR-13.16.55.2-1, 2014-SR-13.18.57.2-1,
      *>     SR-13.18.57.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13r-type-clause-legal
      *> source-format: fixed
      *>---
      *> §2023:13.18.57.3 SR1 "The description of any data item
      *> subordinate to type-name-1 shall not contain a SAME AS clause
      *> that references the subject of this entry or any group item to
      *> which this entry is subordinate."
      *> W-B, subordinate to W-T, names REC, a group to which the entry
      *> R-X TYPE W-T is subordinate.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RTYSA.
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
<<         05 W-B SAME AS REC.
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
       77  V77 TYPE ET.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
