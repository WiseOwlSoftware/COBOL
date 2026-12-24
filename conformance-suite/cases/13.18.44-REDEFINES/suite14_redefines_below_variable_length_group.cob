      *>--- conformance-case
      *> id: suite14_redefines_below_variable_length_group
      *> rules: [SR-13.18.44.3-17, 2014-SR-13.18.44.2-17]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2014:13.18.44.2 SR17: "Neither data-name-2 nor the subject of
      *> the entry shall be a variable-length group or a dynamic-length
      *> elementary item."
      *> §2014:13.18.44.2 SR17: "REDEFINES may however be specified in
      *> an entry subordinate to a variable-length group"
      *> The REDEFINES clause stands in an entry subordinate to a
      *> variable-length group, and neither its subject nor the item it
      *> names is of variable length.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1OHJEB9.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 D PIC X DYNAMIC LENGTH.
          05 E PIC X(4).
          05 F REDEFINES E PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "1234" TO E
           MOVE "LONGER" TO D
           ADD 1 TO F
           DISPLAY E D
           STOP RUN.
