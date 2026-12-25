      *>--- conformance-case
      *> id: value-condition-name-of-a-strong-group
      *> rules: [SR-13.18.63.3-1, 2014-SR-13.18.63.2-1,
      *>    2002-SR-13.16.61.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: value-condition-name-of-a-strong-group-ok
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.2 SR1: "The subject of the entry shall not be a
      *> strongly-typed group item." §2014:13.18.63.2 SR1 and
      *> §2023:13.18.63.3 SR1 add the variable-length group. The rule
      *> is one of all formats.
      *> Here format 3: the conditional variable G1 is a group of a
      *> type declaration with the STRONG phrase. §2023:13.16.3 SR24 g)
      *> excludes a condition-name of such a group too: no program
      *> breaks the rule of the VALUE clause alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A10VF1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TS TYPEDEF STRONG.
           05  G1.
<<             88  IS-XX VALUE "XX".
               10  F1 PIC X(2).
       01  S TYPE TS.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "XX" TO F1 OF S.
           IF IS-XX OF S DISPLAY "XX".
           STOP RUN.
