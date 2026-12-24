      *>--- conformance-case
      *> id: suite14-redefines-group-below-a-record
      *> rules: [SR-13.18.44.3-17, 2014-SR-13.18.44.2-17]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: suite14_redefines_below_variable_length_group
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2014:13.18.44.2 SR17: "Neither data-name-2 nor the subject of
      *> the entry shall be a variable-length group or a dynamic-length
      *> elementary item."
      *> The item that the REDEFINES clause names is a variable-length
      *> group of level 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WUWYUBV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          03 G.
          07 D PIC X DYNAMIC LENGTH.
          07 E PIC X(4).
<<        03 B REDEFINES G PIC X(4).
       01 Z PIC X VALUE "Z".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY Z
           STOP RUN.
