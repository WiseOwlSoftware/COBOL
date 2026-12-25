      *>--- conformance-case
      *> id: group-usage-below-a-strong-type
      *> rules: [SR-13.18.29.3-1, 2014-SR-13.18.29.2-1,
      *>    2002-SR-13.16.27.2-1]
      *> flag: {kind: syntax, at: {from: 2002}, conflict: "G, which
      *>    has the GROUP-USAGE clause, and V, whose TYPE clause
      *>    makes G strongly typed"}
      *> control: group-usage-below-a-strong-type-control
      *> source-format: fixed
      *>---
      *> §2002:13.16.27.2 SR1 (§2014:13.18.29.2 SR1, §2023:13.18.29.3
      *> SR1): the GROUP-USAGE clause "may be specified only if the
      *> subject of the entry is a group item that is not strongly
      *> typed". §2002:8.5.3: an item "subordinate to a group item
      *> described with the TYPE clause that references a type
      *> declaration" with the STRONG phrase is strongly typed. G has
      *> the clause and is subordinate to V, whose type T is STRONG.
      *> Fails if STRONG is looked for in the entry of the clause
      *> alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M28GUS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T IS TYPEDEF STRONG.
<<        05 G GROUP-USAGE NATIONAL.
             10 A PIC N(2).
<<     01 V TYPE T.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RUN"
           STOP RUN.
