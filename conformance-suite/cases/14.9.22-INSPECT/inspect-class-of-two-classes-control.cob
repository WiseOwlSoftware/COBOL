*>--- conformance-case
*> id: inspect-class-of-two-classes-control
*> rules: [2002-SR-14.8.21.2-4, 2014-SR-14.9.21.2-4, SR-14.9.22.3-4]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of inspect-class-of-literal-3-in-format-3 and inspect-class-of-boolean-literal-1-over-national: the operands
*> of each statement are of one class. There are two A in XV, which become C, and two B in NV: the count is 4.
IDENTIFICATION DIVISION.
PROGRAM-ID. INSCLSOK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 XV PIC X(4) VALUE "ABAB".
01 NV PIC N(4) USAGE NATIONAL VALUE N"ABAB".
01 C1 PIC 9 VALUE 0.
01 C1-E PIC X.
PROCEDURE DIVISION.
MAIN-P.
    INSPECT XV TALLYING C1 FOR ALL "A" REPLACING ALL "A" BY "C"
    INSPECT NV TALLYING C1 FOR ALL N"B"
    MOVE C1 TO C1-E
    DISPLAY C1-E " " XV
    STOP RUN.
