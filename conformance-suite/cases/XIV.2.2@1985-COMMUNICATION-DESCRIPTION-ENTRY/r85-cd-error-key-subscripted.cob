      *>--- conformance-case
      *> id: r85-cd-error-key-subscripted
      *> rules: [1985-SR-XIV.2.2.3-11]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-cd-error-key-subscripted-control
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:XIV.2.2.3 SR11: "In this case, subscripting is not
      *> permitted when referencing these data items." The entry has no
      *> DESTINATION TABLE OCCURS clause, and the reference to the
      *> error key has a subscript.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85CZF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K-A PIC X(5) VALUE "KEY01".
       01  K-N PIC 9(5) VALUE 12345.
       COMMUNICATION SECTION.
       CD  COUT FOR OUTPUT
           DESTINATION COUNT IS O-CNT
           STATUS KEY IS O-ST
           ERROR KEY IS O-ERR
           SYMBOLIC DESTINATION IS O-DEST.
       PROCEDURE DIVISION.
       MAIN-P.
           GO TO DONE-P.
       NEVER-P.
<<         MOVE "1" TO O-ERR (1).
       DONE-P.
           DISPLAY "DONE".
           STOP RUN.
