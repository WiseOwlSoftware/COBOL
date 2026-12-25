      *>--- conformance-case
      *> id: typedef-member-of-two-groups-unqualified-control
      *> rules: [2002-GR-13.16.56.3-1, 2014-GR-13.18.58.3-1,
      *>     GR-13.18.58.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.58.4 GR1: the data-names of a type may be
      *> referenced "only as subordinate items of groups defined using
      *> the type-name". "If there is more than one such group,
      *> qualification with the name of the group is necessary": M1 is
      *> qualified by G1 and by G2. H is the only group of T2, so M2
      *> needs none. Fails if M2 is refused, or if M1 OF G1 and M1 OF
      *> G2 are one item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TDTWOGC.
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
           MOVE "AB" TO M1 OF G1.
           MOVE "CD" TO M1 OF G2.
           MOVE "EF" TO M2.
           DISPLAY M1 OF G1 M1 OF G2 M2.
           STOP RUN.
