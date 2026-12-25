*>--- conformance-case
*> id: pb8066-program-address-numeric-literal-control
*> rules: [FMT-8.4.3.13.2, SR-8.4.3.13.3-2, 2002-FMT-8.4.2.12.1,
*>    2002-SR-8.4.2.12.2-2, 2014-SR-8.4.2.13.2-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb8066-program-address-numeric-literal:
*> the same program with the violation removed.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8066P-C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 PP USAGE PROGRAM-POINTER.
PROCEDURE DIVISION.
MP.
    SET PP TO ADDRESS OF PROGRAM "NOSUCHPG"
    DISPLAY "x"
    STOP RUN.
