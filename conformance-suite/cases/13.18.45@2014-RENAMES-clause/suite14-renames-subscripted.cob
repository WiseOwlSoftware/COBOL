      *>--- conformance-case
      *> id: suite14-renames-subscripted
      *> rules: [2014-SR-13.18.45.2-3]
      *> flag: {kind: syntax, at: [2014]}
      *> control: suite14_renames_unsubscripted
      *> source-format: fixed
      *>---
      *> §2014:13.18.45.2 SR3: "Data-name-1 shall not be subscripted."
      *> The name of the level 66 entry is subscripted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1X80AFB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A PIC X VALUE "1".
          05 B PIC X VALUE "2".
          05 C PIC X VALUE "3".
       66 X RENAMES B THRU C.
       PROCEDURE DIVISION.
       MAIN-P.
<<         DISPLAY X OF REC (1)
           STOP RUN.
