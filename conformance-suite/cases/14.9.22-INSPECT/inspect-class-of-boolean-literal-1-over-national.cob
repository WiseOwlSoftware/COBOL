*>--- conformance-case
*> id: inspect-class-of-boolean-literal-1-over-national
*> rules: [2002-SR-14.8.21.2-4, 2014-SR-14.9.21.2-4, SR-14.9.22.3-4]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: inspect-class-of-two-classes-control
*> source-format: free
*>---
*> §2023:14.9.22.3 SR4 (§2014:14.9.21.2 SR4, §2002:14.8.21.2 SR4): if any operand is of class boolean or national, "then
*> all shall reference a data item or literal of class boolean or national, respectively". In the marked statement
*> identifier-1 is national and literal-1 boolean. Fails if a compiler asks only that each operand is of one of the two.
IDENTIFICATION DIVISION.
PROGRAM-ID. INSBONAT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 XV PIC X(4) VALUE "ABAB".
01 NV PIC N(4) USAGE NATIONAL VALUE N"ABAB".
01 C1 PIC 9 VALUE 0.
01 C1-E PIC X.
PROCEDURE DIVISION.
MAIN-P.
    INSPECT XV TALLYING C1 FOR ALL "A" REPLACING ALL "A" BY "C"
    INSPECT NV TALLYING C1 FOR ALL B"1" *> <<
    MOVE C1 TO C1-E
    DISPLAY C1-E " " XV
    STOP RUN.
