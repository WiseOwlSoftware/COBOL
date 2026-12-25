      *>--- conformance-case
      *> id: pb7895-content-entry-of-a-strong-group
      *> rules: [SR-13.18.63.3-1, 2014-SR-13.18.63.2-1,
      *>    2002-SR-13.16.61.2-1]
      *> flag: {kind: syntax, at: {from: 2002}, conflict: "the
      *>    entry of a value and the item S that takes the strong
      *>    type"}
      *> control: pb7895-content-entry-of-a-strong-group-ok
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.2 SR1: "The subject of the entry shall not be a
      *> strongly-typed group item." §2014:13.18.63.2 SR1 and
      *> §2023:13.18.63.3 SR1 add the variable-length group. The rule
      *> is one of all formats.
      *> Here format 5: the level 88 entry of G1 has the
      *> content-validation format, whose condition-name is optional,
      *> and G1 is a group of the strong type TS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7895A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TS TYPEDEF STRONG.
          05 G1.
<<           88 VALUE "XX" IS INVALID.
             10 F1 PIC X(2).
<<     01 S TYPE TS.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "RAN"
           STOP RUN.
