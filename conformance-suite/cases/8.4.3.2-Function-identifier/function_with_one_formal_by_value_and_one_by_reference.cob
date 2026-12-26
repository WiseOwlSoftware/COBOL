*>--- conformance-case
*> id: function_with_one_formal_by_value_and_one_by_reference
*> rules: [2002-GR-8.4.2.2.3-4, 2014-GR-8.4.2.2.3-5, GR-8.4.3.2.4-5]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:8.4.3.2.4 GR5 (§2002:8.4.2.2.3 GR4, §2014:8.4.2.2.3 GR5): the manner "used for passing each argument" is
*> that of "the corresponding formal parameter". Each function has one formal BY VALUE and one BY REFERENCE, in the
*> two orders. It adds 1 to the EXTERNAL items WX and WY, which are the arguments, and returns A * 100 + B: the formal
*> BY VALUE is a copy made before that and keeps its value, the formal BY REFERENCE is the argument and has the 1 more.
*> WX = 7 and WY = 20: value then reference 7 * 100 + 21 = 721, reference then value 8 * 100 + 20 = 820.
*> Fails if the manner of the first formal, or of the last one, serves both arguments (720, 821).
IDENTIFICATION DIVISION.
FUNCTION-ID. MANVALREF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WX PIC 9(4) EXTERNAL.
01 WY PIC 9(4) EXTERNAL.
LINKAGE SECTION.
01 A PIC 9(4).
01 B PIC 9(4).
01 R PIC 9(4).
PROCEDURE DIVISION USING BY VALUE A BY REFERENCE B RETURNING R.
MAIN-P.
    ADD 1 TO WX
    ADD 1 TO WY
    COMPUTE R = A * 100 + B
    GOBACK.
END FUNCTION MANVALREF.
IDENTIFICATION DIVISION.
FUNCTION-ID. MANREFVAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WX PIC 9(4) EXTERNAL.
01 WY PIC 9(4) EXTERNAL.
LINKAGE SECTION.
01 A PIC 9(4).
01 B PIC 9(4).
01 R PIC 9(4).
PROCEDURE DIVISION USING BY REFERENCE A BY VALUE B RETURNING R.
MAIN-P.
    ADD 1 TO WX
    ADD 1 TO WY
    COMPUTE R = A * 100 + B
    GOBACK.
END FUNCTION MANREFVAL.
IDENTIFICATION DIVISION.
PROGRAM-ID. MANEACH.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION MANVALREF
    FUNCTION MANREFVAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WX PIC 9(4) EXTERNAL.
01 WY PIC 9(4) EXTERNAL.
01 E PIC ZZZ9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE 7 TO WX
    MOVE 20 TO WY
    MOVE FUNCTION MANVALREF(WX WY) TO E
    DISPLAY "VALUE, REFERENCE " E
    MOVE 7 TO WX
    MOVE 20 TO WY
    MOVE FUNCTION MANREFVAL(WX WY) TO E
    DISPLAY "REFERENCE, VALUE " E
    STOP RUN.
END PROGRAM MANEACH.
