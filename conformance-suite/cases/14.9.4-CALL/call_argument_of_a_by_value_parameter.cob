*>--- conformance-case
*> id: call_argument_of_a_by_value_parameter
*> rules: [2002-GR-14.8.4.3-9, 2014-GR-14.9.4.3-9, GR-14.9.4.4-9]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.4.4 GR9 b) (§2014:14.9.4.3 GR9, §2002:14.8.4.3 GR9): for an argument without BY REFERENCE, BY
*> CONTENT or BY VALUE, "When the BY VALUE phrase is specified or implied for the corresponding formal parameter,
*> BY VALUE is assumed."
*> The called program gives its formal parameter another value. The argument keeps 5.
*> A compiler that passes the argument by reference displays 99 at the end.
IDENTIFICATION DIVISION.
PROGRAM-ID. CABVM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9(4) VALUE 5.
01 E PIC ZZZ9.
PROCEDURE DIVISION.
P1.
    CALL "CABVS" AS NESTED USING N
    MOVE N TO E
    DISPLAY "ARGUMENT  " E
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. CABVS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 F PIC ZZZ9.
LINKAGE SECTION.
01 L PIC 9(4).
PROCEDURE DIVISION USING BY VALUE L.
P2.
    MOVE L TO F
    DISPLAY "PARAMETER " F
    MOVE 99 TO L
    MOVE L TO F
    DISPLAY "PARAMETER " F
    GOBACK.
END PROGRAM CABVS.
END PROGRAM CABVM.
