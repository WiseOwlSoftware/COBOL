      *>--- conformance-case
      *> id: type-strong-redefined-in-part-flagged
      *> rules: [2002-SR-13.16.55.2-4, 2014-SR-13.18.57.2-4,
      *>     SR-13.18.57.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13r-type-clause-legal
      *> source-format: fixed
      *>---
      *> §2023:13.18.57.3 SR4 (§2014:13.18.57.2 SR4, §2002:13.16.55.2
      *> SR4): the subject of an entry whose type is strong "shall not
      *> be implicitly or explicitly redefined in whole or in part." S1
      *> has four characters and R2 redefines the first two. Fails if
      *> only a redefinition of the whole item is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYRDPT.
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
<<     01  R2 REDEFINES S1 PIC X(2).
       01  LV.
           05 L-S TYPE T.
       77  V77 TYPE ET.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
