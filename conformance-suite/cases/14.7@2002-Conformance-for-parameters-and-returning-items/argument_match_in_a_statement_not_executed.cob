*>--- conformance-case
*> id: argument_match_in_a_statement_not_executed
*> rules: [GR-14.8.1-p1, 2014-GR-14.8-p1, 2002-GR-14.7-p1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.8.1 (§2014:14.8, §2002:14.7): "The conformance rules for parameters and returning items apply at
*> compile time when an explicit reference is made to them from a syntax rule." The syntax rules of the CALL
*> statement refer to them (§2023:14.9.4.3 SR25, §2014:14.9.4.2 SR25, §2002:14.8.4.2 SR22).
*> The argument and the formal parameter are described alike: the program is compiled, and the condition before
*> the CALL statement is false.
IDENTIFICATION DIVISION.
PROGRAM-ID. AMTEM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 1.
01 A PIC X(4) VALUE "ABCD".
PROCEDURE DIVISION.
M-P.
    DISPLAY "RUNS"
    IF N = 2
        CALL "AMTES" AS NESTED USING BY REFERENCE A
    END-IF
    DISPLAY "NOT CALLED"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. AMTES.
DATA DIVISION.
LINKAGE SECTION.
01 F PIC X(4).
PROCEDURE DIVISION USING BY REFERENCE F.
S-P.
    DISPLAY "CALLED"
    GOBACK.
END PROGRAM AMTES.
END PROGRAM AMTEM.
