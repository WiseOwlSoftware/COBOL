      *>--- conformance-case
      *> id: receive-from-output-cd
      *> rules: [1985-SR-XIV.3.5.3-1]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: receive-from-output-cd-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVOUT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 M PIC X(10).
       COMMUNICATION SECTION.
       CD CDOUT FOR OUTPUT.
       01 CDREC.
          05 A1 PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         RECEIVE CDOUT MESSAGE INTO M.
           STOP RUN.
