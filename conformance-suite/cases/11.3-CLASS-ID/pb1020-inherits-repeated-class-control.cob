*>--- conformance-case
*> id: pb1020-inherits-repeated-class-control
*> rules: [2014-SR-11.3.2-7, 2002-SR-11.2.2-8, SR-11.3.3-7]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb1020-inherits-repeated-class:
*> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1020BK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS PB1020BK.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1020CK INHERITS FROM PB1020BK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1020BK.
       END CLASS PB1020CK.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1020MK.
PROCEDURE DIVISION.
    STOP RUN.
END PROGRAM PB1020MK.
