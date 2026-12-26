      *>--- conformance-case
      *> id: destination-over-an-inner-validate-status-item-control
      *> rules: [SR-13.18.18.3-2, 2014-SR-13.18.18.2-2,
      *>    2002-SR-13.16.17.2-2]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of destination-over-an-inner-validate-status-item:
      *> M has no VALIDATE-STATUS clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DV2LVC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 A PIC 9 VALUE 1 DESTINATION
<<            OUT-G.
       01 OUT-G.
          05 OUT-A PIC 9.
          05 OUT-H.
             10 M PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE REC
           DISPLAY "OK"
           STOP RUN.
