      *>--- conformance-case
      *> id: g2-value-sr1-f2-strong
      *> rules: [SR-13.18.63.3-1, 2014-SR-13.18.63.2-1,
      *>    2002-SR-13.16.61.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2-value-sr1-f2-strong-ok
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.2 SR1: "The subject of the entry shall not be a
      *> strongly-typed group item." §2014:13.18.63.2 SR1 and
      *> §2023:13.18.63.3 SR1 add the variable-length group. The rule
      *> is one of all formats.
      *> Here format 2: E takes the strong type ST, so it is a
      *> strongly-typed group item (§2002:8.5.3). No literal is of the
      *> category of such a group, so the rule on the category of a
      *> group's literal (§2002:13.16.61.2 SR11) is broken with it: no
      *> program breaks SR1 alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2V01T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ST TYPEDEF STRONG.
           05 S1 PIC X(2).
       01  OT TYPEDEF STRONG.
<<         05 E TYPE ST OCCURS 3 VALUES "AB" FROM (1).
       01  V TYPE OT.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY S1 (1) S1 (3).
           STOP RUN.
