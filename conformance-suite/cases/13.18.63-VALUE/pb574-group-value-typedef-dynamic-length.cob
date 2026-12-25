      *>--- conformance-case
      *> id: pb574-group-value-typedef-dynamic-length
      *> rules: [SR-13.18.63.3-1, 2014-SR-13.18.63.2-1]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: pb574-group-value-typedef-dynamic-length-control
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR1: "The subject of the entry shall not be a
      *> strongly-typed group item or a variable-length group." "A
      *> variable-length group is a group item whose data description
      *> has at least one dynamic-length elementary item or
      *> dynamic-capacity table as a subordinate item"
      *> (§2023:8.5.1.12.1).
      *> The TYPE clause gives R the subordinate items of T
      *> (§2023:13.18.57.4 GR2a), D among them, two levels below. Fails
      *> if only a dynamic-capacity table makes a group one of variable
      *> length, or if the items that a type gives are not looked at.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB574N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF.
          05 G.
             10 D PIC X DYNAMIC LENGTH.
<<     01 R TYPE T VALUE "AB".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
