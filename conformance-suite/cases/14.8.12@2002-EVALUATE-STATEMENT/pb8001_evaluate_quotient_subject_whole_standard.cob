*>--- conformance-case
*> id: pb8001_evaluate_quotient_subject_whole_standard
*> rules: [2002-GR-14.8.12.3-3, 2002-GR-14.8.12.3-4, 2002-GR-8.4.2.2.3-2,
*>    2014-GR-14.9.12.3-3, 2014-GR-14.9.12.3-4, 2014-GR-8.4.2.2.3-2]
*> accept: [2002, 2014]
*> requires: [arithmetic-standard-2002]
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.8.12.3 GR3 c) (§2014:14.9.12.3 GR3 c): "Any selection subject specified by arithmetic-expression-1 is assigned a numeric
*> value according to the rules for evaluating an arithmetic expression", at the beginning of the statement, and GR4 a) compares that value
*> with each selection object. Under ARITHMETIC IS STANDARD a quotient has 32 digits (§2002:8.8.1.3.1, §2014:8.8.1.3.1), so
*> 1. A / B is equal to the same quotient written as an object, and 2. not less than it;
*> 3. 1 / 10**18 / 10**6 is not zero;
*> 4. a user function in the first object, which changes the external item A, does not change the subject;
*> 5. an argument is evaluated in its place in the list (§2002:8.4.2.2.3 GR2, §2014:8.4.2.2.3 GR2), before the function after it changes A, and MAX returns it
*>    whole: 30 decimals of 4 / 7.
IDENTIFICATION DIVISION.
FUNCTION-ID. PB8001C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 9 EXTERNAL.
LINKAGE SECTION.
01 R PIC 9.
PROCEDURE DIVISION RETURNING R.
    MOVE 1 TO A
    MOVE 0 TO R
    GOBACK.
END FUNCTION PB8001C.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8001D.
OPTIONS.
    ARITHMETIC IS STANDARD.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION PB8001C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 9 EXTERNAL.
01 B PIC 9 VALUE 7.
01 R PIC 9.9(30).
PROCEDURE DIVISION.
MAIN.
    MOVE 4 TO A
    EVALUATE A / B
        WHEN 9 DISPLAY "1 NO"
        WHEN A / B DISPLAY "1 EQUAL"
        WHEN OTHER DISPLAY "1 OTHER"
    END-EVALUATE
    EVALUATE A / B
        WHEN 9 DISPLAY "2 NO"
        WHEN < A / B DISPLAY "2 LESS"
        WHEN OTHER DISPLAY "2 NOT LESS"
    END-EVALUATE
    EVALUATE 1 / 1000000000000000000 / 1000000
        WHEN 9 DISPLAY "3 NO"
        WHEN 0 DISPLAY "3 ZERO"
        WHEN OTHER DISPLAY "3 NOT ZERO"
    END-EVALUATE
    EVALUATE A / B
        WHEN PB8001C DISPLAY "4 NO"
        WHEN 4 / 7 DISPLAY "4 EQUAL"
        WHEN OTHER DISPLAY "4 OTHER"
    END-EVALUATE
    DISPLAY "4 A IS " A
    MOVE 4 TO A
    COMPUTE R = FUNCTION MAX(A / B PB8001C)
    DISPLAY "5 " R
    STOP RUN.
END PROGRAM PB8001D.
