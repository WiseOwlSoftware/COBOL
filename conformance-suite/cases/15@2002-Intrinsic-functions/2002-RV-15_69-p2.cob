*>--- conformance-case
*> id: 2002-RV-15_69-p2
*> rules: [2002-RV-15.69-p2, 2014-RV-15.79-p2, RV-15.85.1-p2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:15.69 p2: "The function type is alphanumeric." §2002:8.8.1 p1: "An arithmetic expression may be an identifier
*> referencing a numeric data item, a numeric literal, the figurative constant ZERO". A refusal: the COMPUTE statement
*> has the alphanumeric function STANDARD-COMPARE as its arithmetic expression. A compiler that takes the function as
*> numeric accepts it.
*> The later texts have the same rule: §2014:15.79 p2, §2023:15.85.1 p2.
IDENTIFICATION DIVISION.
PROGRAM-ID. STDCMPN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  N PIC 9.
PROCEDURE DIVISION.
MAIN-PARA.
    COMPUTE N = FUNCTION STANDARD-COMPARE("A" "B")
    DISPLAY "ACCEPTED"
    STOP RUN.
