*>--- conformance-case
*> id: pb780-call-numeric-constant-control
*> rules: [SR-13.10.3-2, 2014-SR-13.10.2-2, 2002-SR-13.9.2-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb780-call-numeric-constant: K9 stands for the alphanumeric literal "PB780CNS", the name of the
*> contained program, which the CALL statement activates.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB780CN9K.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K9 CONSTANT AS "PB780CNS".
PROCEDURE DIVISION.
MAIN-P.
    CALL K9
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB780CNS.
PROCEDURE DIVISION.
SUB-P.
    DISPLAY "CALLED"
    EXIT PROGRAM.
END PROGRAM PB780CNS.
END PROGRAM PB780CN9K.
