      *>--- conformance-case
      *> id: l1m7-program-address-receiving-control
      *> rules: [SR-8.4.3.13.3-4, 2014-SR-8.4.2.13.2-4,
      *>    2002-SR-8.4.2.12.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> l1m7-program-address-receiving:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1M7PAR-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           SET PP TO ADDRESS OF PROGRAM "L1M7PAS"
           CONTINUE
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM L1M7PAR-C.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1M7PAS-C.
       PROCEDURE DIVISION.
           GOBACK.
       END PROGRAM L1M7PAS-C.
