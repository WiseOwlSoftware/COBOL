*>--- conformance-case
*> id: concatenation_zero_length_literals
*> rules: [GR-8.8.3.3-2, 2014-GR-8.8.3.3-2]
*> accept: {from: 2014}
*> source-format: free
*>---
*> §2014:8.8.3.3 GR2: "If both literal-1 and literal-2 are specified and both are zero-length literals the value of the
*> concatenation expression is a zero-length literal." Beside a literal that is not of length zero, a zero-length literal
*> adds nothing: the value is "the concatenation of the value of the literals". LENGTH shows each length.
*> The 2002 text has no such sentence, so the test begins at 2014.
IDENTIFICATION DIVISION.
PROGRAM-ID. CATZERO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 L PIC 9(2).
01 LE PIC Z9.
01 A PIC X(4) VALUE "AB" & "" & "CD".
PROCEDURE DIVISION.
M1.
    MOVE FUNCTION LENGTH ("" & "") TO L
    MOVE L TO LE
    DISPLAY "BOTH ZERO-LENGTH " LE
    MOVE FUNCTION LENGTH ("" & "AB") TO L
    MOVE L TO LE
    DISPLAY "FIRST ZERO-LENGTH " LE
    MOVE FUNCTION LENGTH ("AB" & "" & "C") TO L
    MOVE L TO LE
    DISPLAY "SECOND ZERO-LENGTH " LE
    MOVE FUNCTION LENGTH (N"" & N"") TO L
    MOVE L TO LE
    DISPLAY "NATIONAL " LE
    DISPLAY A
    STOP RUN.
