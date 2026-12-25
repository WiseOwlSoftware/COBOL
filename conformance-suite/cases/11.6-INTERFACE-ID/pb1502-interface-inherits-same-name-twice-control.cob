*>--- conformance-case
*> id: pb1502-interface-inherits-same-name-twice-control
*> rules: [SR-11.6.3-6, 2014-SR-11.6.2-6]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The control of pb1502-interface-inherits-same-name-twice:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1502N4K.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
       END PROGRAM PB1502N4K.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. N6AK.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE N6AK.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. N6BK INHERITS FROM N6AK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE N6AK.
       END INTERFACE N6BK.
