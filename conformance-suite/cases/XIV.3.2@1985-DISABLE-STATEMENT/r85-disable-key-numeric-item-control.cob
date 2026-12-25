      *>--- conformance-case
      *> id: r85-disable-key-numeric-item-control
      *> rules: [1985-SR-XIV.3.2.3-4]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:XIV.3.2.3 SR4: "Literal-1 or the content of the data
      *> item referenced by identifier-1 must be defined as
      *> alphanumeric." The program without the violation; the control
      *> of r85-disable-key-numeric-item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85X2C.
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
<<         DISABLE OUTPUT COUT WITH KEY K-A.
       DONE-P.
           DISPLAY "DONE".
           STOP RUN.
