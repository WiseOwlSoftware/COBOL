      *>--- conformance-case
      *> id: GR-8_5_3_1-p3
      *> rules: [GR-8.5.3.1-p3, 2014-GR-8.5.3-p3, 2002-GR-8.5.3-p3]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The MOVE
      *>    violates syntax rule 2 of 14.9.25.3"}
      *> control: subordinate_group_of_a_strong_type_control
      *> source-format: fixed
      *>---
      *> §2023:8.5.3.1 (§2002:8.5.3 and §2014:8.5.3 likewise): a typed
      *> group item is strongly typed when "The item is subordinate to
      *> a group item described with the TYPE clause that references a
      *> type declaration specifying the STRONG phrase." SUBG OF U is
      *> such an item. PLAIN-G is a group of the same length and no
      *> type, and "If identifier-2 references a strongly-typed group
      *> item, identifier-1 shall be specified and be described as a
      *> group item of the same type." (§2023:14.9.25.3 SR2) The marked
      *> MOVE violates it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R8A15DF2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OUT-T TYPEDEF STRONG.
           05  SUBG.
               10  SX PIC X(2).
       01  S TYPE OUT-T.
       01  U TYPE OUT-T.
       01  PLAIN-G.
           05  PX PIC X(2) VALUE "AB".
       01  X PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE PX TO SX OF S
           MOVE "--" TO SX OF U
<<         MOVE PLAIN-G TO SUBG OF U
           MOVE SX OF U TO X
           DISPLAY X
           STOP RUN.
