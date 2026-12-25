      *>--- conformance-case
      *> id: pb204-nested-vlg-position
      *> rules: [GR-8.5.1.12.1-p4, GR-8.5.1.12.1-3, 2014-GR-8.5.1.9-3,
      *>    SR-14.8.2.2-p3, 2014-SR-14.8.1.1-p3, SR-14.9.4.3-25,
      *>    2014-GR-8.5.1.9.1-p1]
      *> flag: {kind: syntax, at: {from: 2014}, why: "Both group
      *>    descriptions and the CALL are in the source text"}
      *> control: call_with_compatible_variable_length_groups
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:14.8.2.2 (§2014:14.8.1.1): "If either the formal
      *> parameter or the argument is a variable length group, the
      *> formal parameter and the argument shall be compatible";
      *> §2023:14.8.3.2 (§2014:14.8.2.1) asks the same of the two
      *> returning items. Groups are compatible when "For each
      *> dynamic-length elementary item in either group there is a
      *> corresponding dynamic-length elementary item in the other
      *> group" (§2023:8.5.1.12.1 item 3, §2014:8.5.1.9): one that
      *> starts "at the same relative byte positions within their
      *> groups" (§2023:8.5.1.12.2, §2014:8.5.1.9.1).
      *> VD stands after three characters of the argument and LD after
      *> four of the formal parameter, so neither has a corresponding
      *> item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VGC1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  VG.
           05  VF PIC X(3) VALUE "ABC".
           05  VD PIC X DYNAMIC LENGTH VALUE "WXYZ".
           05  VT PIC X(2) VALUE "PQ".
       01  RG.
           05  R1 PIC X(3).
           05  R2 PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "VGC1U" AS NESTED USING VG
           CALL "VGC1R" AS NESTED RETURNING RG
           DISPLAY "[" R1 "][" R2 "]"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VGC1U.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LG.
           05  LF PIC X(4).
           05  LD PIC X DYNAMIC LENGTH.
           05  LT PIC X.
       PROCEDURE DIVISION USING LG.
       MAIN-P.
           DISPLAY "[" LF "][" LD "][" LT "]"
           GOBACK.
       END PROGRAM VGC1U.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VGC1R.
       DATA DIVISION.
       LINKAGE SECTION.
       01  SG.
           05  S1 PIC X(3).
           05  S2 PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION RETURNING SG.
       MAIN-P.
           MOVE "RET" TO S1
           MOVE "UVWXY" TO S2
           GOBACK.
       END PROGRAM VGC1R.
       END PROGRAM VGC1.
