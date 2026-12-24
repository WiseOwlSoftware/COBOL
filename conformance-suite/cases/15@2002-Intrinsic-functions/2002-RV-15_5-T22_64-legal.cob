*>--- conformance-case
*> id: 2002-RV-15_5-T22_64-legal
*> rules: [2002-RV-15.5-T22.64, 2014-RV-15.6-T22.73, RV-15.6-T21.79]
*> accept: {from: 2002}
*> requires: [A.3-25, A.4.9]
*> source-format: free
*> portable: unverified
*>---
*> §2002:15.5 Table 22 row 64: "A character indicating the result of comparing argument-1 to argument-2 using the
*> ordering specified by argument-3 at the comparison level specified by argument-4" §2002:15.69.3 RV2: "the
*> EC-ORDER-NOT-SUPPORTED exception condition is set to exist". §2002:15.69.3 RV4: "trailing spaces are truncated from
*> the operands". The function returns = for ABC and ABC with two spaces, and < and > for ABC and ABD in the two orders,
*> which every ordering table of ISO/IEC 14651 has. Where the function is not supported, the exception condition is set
*> and the declarative prints the same line. A function that returns another character, that exchanges < and >, or that
*> is not supported and sets no condition, prints another line.
*> The later texts have the same rule: §2014:15.6 Table 22 row 73, §2023:15.6 Table 21 row 79.
>>TURN EC-ORDER-NOT-SUPPORTED CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. STDCMP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  R1 PIC X VALUE "?".
01  R2 PIC X VALUE "?".
01  R3 PIC X VALUE "?".
PROCEDURE DIVISION.
DECLARATIVES.
ORD-SECT SECTION.
    USE AFTER EXCEPTION CONDITION EC-ORDER-NOT-SUPPORTED.
ORD-PARA.
    DISPLAY "COMPARED BY THE TABLE OR NOT SUPPORTED"
    STOP RUN.
END DECLARATIVES.
MAIN-SECT SECTION.
MAIN-PARA.
    MOVE FUNCTION STANDARD-COMPARE ("ABC" "ABC  ") TO R1
    MOVE FUNCTION STANDARD-COMPARE ("ABC" "ABD") TO R2
    MOVE FUNCTION STANDARD-COMPARE ("ABD" "ABC") TO R3
    IF R1 = "=" AND R2 = "<" AND R3 = ">"
        DISPLAY "COMPARED BY THE TABLE OR NOT SUPPORTED"
    ELSE
        DISPLAY "RESULTS " R1 R2 R3
    END-IF
    STOP RUN.
