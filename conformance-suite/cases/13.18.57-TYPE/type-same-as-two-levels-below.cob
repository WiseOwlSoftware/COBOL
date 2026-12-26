      *>--- conformance-case
      *> id: type-same-as-two-levels-below
      *> rules: [2002-SR-13.16.55.2-1, 2014-SR-13.18.57.2-1,
      *>    SR-13.18.57.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: type-same-as-two-levels-below-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.57.3 SR1 (§2014:13.18.57.2 SR1, §2002:13.16.55.2
      *> SR1): "The description of any data item subordinate to
      *> type-name-1 shall not contain a SAME AS clause that references
      *> the subject of this entry or any group item to which this
      *> entry is subordinate."
      *> The entry X TYPE T is subordinate to R, and T-B, two levels
      *> below T, is described SAME AS R. Fails if a compiler looks
      *> only at the entries immediately below the type-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1310TS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P PIC X.
       01  T TYPEDEF.
           05  T-A PIC X.
           05  T-G.
<<             10  T-B SAME AS R.
       01  R.
           05  X TYPE T.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "AB" TO R.
           DISPLAY "[" T-A OF X "]".
           STOP RUN.
