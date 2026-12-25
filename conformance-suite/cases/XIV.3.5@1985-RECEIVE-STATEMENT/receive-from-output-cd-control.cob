      *>--- conformance-case
      *> id: receive-from-output-cd-control
      *> rules: [1985-SR-XIV.3.5.3-1]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> The control of
      *> receive-from-output-cd:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVOUT-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 M PIC X(10).
       COMMUNICATION SECTION.
       CD CDOUT FOR OUTPUT.
       01 CDREC.
          05 A1 PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "DONE".
           STOP RUN.
