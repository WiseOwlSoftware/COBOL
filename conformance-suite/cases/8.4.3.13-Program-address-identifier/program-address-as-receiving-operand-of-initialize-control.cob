*>--- conformance-case
*> id: program-address-as-receiving-operand-of-initialize-control
*> rules: [SR-8.4.3.13.3-4, 2014-SR-8.4.2.13.2-4, 2002-SR-8.4.2.12.2-4]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of program-address-as-receiving-operand-of-initialize: the
*> operand of INITIALIZE is a program-pointer, which held the address of a
*> program. INITIALIZE sets it to NULL.
IDENTIFICATION DIVISION.
PROGRAM-ID. R3BPAIC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 PP USAGE PROGRAM-POINTER.
PROCEDURE DIVISION.
MAIN-P.
    SET PP TO ADDRESS OF PROGRAM "R3BPAICS"
    INITIALIZE PP
    IF PP = NULL DISPLAY "NULL" ELSE DISPLAY "NOT NULL" END-IF
    STOP RUN.
END PROGRAM R3BPAIC.
IDENTIFICATION DIVISION.
PROGRAM-ID. R3BPAICS.
PROCEDURE DIVISION.
MAIN-P.
    GOBACK.
END PROGRAM R3BPAICS.
