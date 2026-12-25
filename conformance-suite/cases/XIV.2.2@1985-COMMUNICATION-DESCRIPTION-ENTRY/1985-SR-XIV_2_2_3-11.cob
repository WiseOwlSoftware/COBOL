      *>--- conformance-case
      *> id: 1985-SR-XIV_2_2_3-11
      *> rules: [1985-SR-XIV.2.2.3-11]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-XIV_2_2_3-11-control
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:XIV.2.2.3 SR11: "In this case, subscripting is not
      *> permitted when referencing these data items." The entry has no
      *> DESTINATION TABLE OCCURS clause, and the reference to the
      *> symbolic destination has a subscript.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85CYF.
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
<<         MOVE "TERM1" TO O-DEST (1).
       DONE-P.
           DISPLAY "DONE".
           STOP RUN.
