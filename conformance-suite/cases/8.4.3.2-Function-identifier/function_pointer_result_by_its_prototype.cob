*>--- conformance-case
*> id: function_pointer_result_by_its_prototype
*> rules: [GR-8.4.3.2.4-4, 2014-GR-8.4.2.2.3-4,
*>    2014-GR-8.4.2.2.3-1]
*> accept: {from: 2014}
*> source-format: free
*>---
*> §2023:8.4.3.2.4 GR4, §2014:8.4.2.2.3 GR4: the function prototype of the TO "phrase of the USAGE clause in the definition of
*> function-pointer-name-1 is used to determine the characteristics of the activated element"; by GR1 the result has the description of
*> the RETURNING item of that prototype.
*> PT is a pointer TO FTEXT, which returns PIC X(5), and PN one TO FNUM, which returns PIC S9(3)V99 with the value -12.34.
*>  TEXT     PT() is five characters: [HELLO], and LENGTH(PT()) is 5.
*>  NUMBER   PN() is numeric, with its sign and its decimal point: moved to an edited item it is -12.34, and PN() + 1 is -11.34.
*> Fails if a result is read by another prototype than the pointer's, or by one form for every pointer.
IDENTIFICATION DIVISION.
FUNCTION-ID. S23R8FT.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC X(5).
PROCEDURE DIVISION RETURNING R.
MAIN-P.
    MOVE "HELLO" TO R
    GOBACK.
END FUNCTION S23R8FT.
IDENTIFICATION DIVISION.
FUNCTION-ID. S23R8FN.
DATA DIVISION.
LINKAGE SECTION.
01 R PIC S9(3)V99.
PROCEDURE DIVISION RETURNING R.
MAIN-P.
    MOVE -12.34 TO R
    GOBACK.
END FUNCTION S23R8FN.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23R8FP.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION S23R8FT
    FUNCTION S23R8FN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 PT USAGE FUNCTION-POINTER TO S23R8FT.
01 PN USAGE FUNCTION-POINTER TO S23R8FN.
01 T PIC X(8) VALUE SPACES.
01 E PIC -(3)9.99.
01 L PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    SET PT TO ADDRESS OF FUNCTION S23R8FT
    SET PN TO ADDRESS OF FUNCTION S23R8FN
    STRING "[" PT() "]" DELIMITED BY SIZE INTO T
    DISPLAY "TEXT " T
    MOVE FUNCTION LENGTH(PT()) TO L
    DISPLAY "LENGTH " L
    MOVE PN() TO E
    DISPLAY "NUMBER " E
    COMPUTE E = PN() + 1
    DISPLAY "NUMBER " E
    STOP RUN.
END PROGRAM S23R8FP.
