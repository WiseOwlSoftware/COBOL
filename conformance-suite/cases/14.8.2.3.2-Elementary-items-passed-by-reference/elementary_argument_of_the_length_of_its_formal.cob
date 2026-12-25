*>--- conformance-case
*> id: elementary_argument_of_the_length_of_its_formal
*> rules: [GR-14.8.2.3.2-L2.2, 2014-SR-14.8.1.2.1-L2.2, 2002-SR-14.7.1.2.1-L2.2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of elementary-argument-longer-than-its-formal: the same program with a formal parameter of the length of
*> the argument.
IDENTIFICATION DIVISION.
PROGRAM-ID. EATLFM.
PROCEDURE DIVISION.
    DISPLAY "RUNS"
    GOBACK.
END PROGRAM EATLFM.
IDENTIFICATION DIVISION.
PROGRAM-ID. EATLFC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(5) VALUE "ABCDE".
PROCEDURE DIVISION.
P1.
    CALL "EATLFS" AS NESTED USING A *> <<
    GOBACK.
IDENTIFICATION DIVISION.
PROGRAM-ID. EATLFS.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC X(5).
PROCEDURE DIVISION USING L.
P1.
    DISPLAY L
    GOBACK.
END PROGRAM EATLFS.
END PROGRAM EATLFC.
