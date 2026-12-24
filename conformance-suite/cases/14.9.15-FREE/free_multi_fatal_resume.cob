*>--- conformance-case
*> id: free_multi_fatal_resume
*> rules: [GR-14.9.15.4-2]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> §2023:14.9.15.4 GR2, the fatal arm: the first implicit FREE raises EC-BOUND-SUBSCRIPT (fatal), its declarative
*> resumes at the next statement, and "processing resumes at the next implicit FREE statement": Q is freed.
>>TURN EC-BOUND CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. FR7B.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T TYPEDEF STRONG.
   05 PX POINTER OCCURS 3.
01 G TYPE T.
01 I PIC 9 VALUE 5.
01 Q POINTER.
PROCEDURE DIVISION.
DECLARATIVES.
D SECTION. USE AFTER EC EC-BOUND.
DP. DISPLAY "D" RESUME AT NEXT STATEMENT.
END DECLARATIVES.
M SECTION.
MP.
    ALLOCATE 10 CHARACTERS RETURNING Q
    FREE PX(I) Q
    IF Q = NULL DISPLAY "P NULL" END-IF
    DISPLAY "A"
    STOP RUN.
