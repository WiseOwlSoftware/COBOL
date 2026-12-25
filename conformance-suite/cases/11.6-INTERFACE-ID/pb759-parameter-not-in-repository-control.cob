*>--- conformance-case
*> id: pb759-parameter-not-in-repository-control
*> rules: [SR-11.6.3-4, 2014-SR-11.6.2-4, 2002-SR-11.5.2-4]
*> accept: {from: 2002}
*> requires: [A.4.10]
*> source-format: free
*>---
*> The control of pb759-parameter-not-in-repository:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB759NRIK USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       END INTERFACE PB759NRIK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB759NRK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PB759NRK.
