      *>--- conformance-case
      *> id: suite14_renames_unsubscripted
      *> rules: [SR-13.18.45.3-3, 2014-SR-13.18.45.2-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:13.18.45.2 SR3: "Data-name-1 shall not be subscripted."
      *> The name of the level 66 entry is qualified by its record and
      *> not subscripted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WSRW9T6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A PIC X VALUE "1".
          05 B PIC X VALUE "2".
          05 C PIC X VALUE "3".
       66 X RENAMES B THRU C.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY X OF REC
           STOP RUN.
