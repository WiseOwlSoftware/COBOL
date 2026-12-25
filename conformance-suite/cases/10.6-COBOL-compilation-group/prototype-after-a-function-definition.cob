*>--- conformance-case
*> id: prototype-after-a-function-definition
*> rules: [SR-10.6.2-1, 2014-SR-10.6.2-1, 2002-SR-10.5.2-1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: prototype-after-a-function-definition-control
*> source-format: free
*>---
*> §2023:10.6.2 SR1: "Within a compilation group, function-prototypes and program-prototypes shall precede all other types
*> of source units."
*> The function prototype PAFP follows the definition of another function.
*> Fails if a compiler takes the definition of a function and a function prototype for one kind of source unit.
IDENTIFICATION DIVISION.
FUNCTION-ID. PAFD.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC 9.
PROCEDURE DIVISION RETURNING R.
F-P.
    MOVE 1 TO R
    GOBACK.
END FUNCTION PAFD.
IDENTIFICATION DIVISION.
FUNCTION-ID. PAFP IS PROTOTYPE. *> <<
DATA DIVISION.
LINKAGE SECTION.
01 R PIC 9.
PROCEDURE DIVISION RETURNING R.
END FUNCTION PAFP.
IDENTIFICATION DIVISION.
PROGRAM-ID. PAFM.
PROCEDURE DIVISION.
MAIN-P.
    STOP RUN.
END PROGRAM PAFM.
