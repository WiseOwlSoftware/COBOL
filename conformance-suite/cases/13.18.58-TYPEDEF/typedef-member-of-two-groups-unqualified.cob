      *>--- conformance-case
      *> id: typedef-member-of-two-groups-unqualified
      *> rules: [2002-GR-13.16.56.3-1, 2014-GR-13.18.58.3-1,
      *>     GR-13.18.58.4-1]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the two groups and
      *>    the reference stand in the source"}
      *> control: typedef-member-of-two-groups-unqualified-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.58.4 GR1: "If there is more than one such group,
      *> qualification with the name of the group is necessary." G1
      *> and G2 are defined using T1, and the marked statement names
      *> M1 without its group. Fails if the first group, or any one,
      *> is taken.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TDTWOG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T1 TYPEDEF.
           05  M1 PIC X(2).
       01  T2 TYPEDEF.
           05  M2 PIC X(2).
       01  G1 TYPE T1.
       01  G2 TYPE T1.
       01  H TYPE T2.
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE "AB" TO M1.
           MOVE "CD" TO M1 OF G2.
           MOVE "EF" TO M2.
           DISPLAY M1 OF G1 M1 OF G2 M2.
           STOP RUN.
