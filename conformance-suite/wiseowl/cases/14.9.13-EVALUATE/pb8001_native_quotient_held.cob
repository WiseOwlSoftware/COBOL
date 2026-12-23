*>--- conformance-case
*> id: pb8001_native_quotient_held
*> rules: [DOC-A.1-123, GR-14.9.13.4-3, 2014-GR-14.9.12.3-3,
*>    2002-GR-14.8.12.3-3]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> docs/conformance DOC-A.1-123, native arithmetic: a quotient in a value the statement evaluates once and reads later (an EVALUATE
*> selection subject, an argument held for the next one) is evaluated for the scale 38, and a condition evaluates the quotients beside such a
*> value for the same scale. So the five results are those of the portable case pb8001_evaluate_quotient_subject_whole; 6. and 7. have the held
*> value inside a function, on either side of a relation.
IDENTIFICATION DIVISION.
FUNCTION-ID. PB8001E.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 9 EXTERNAL.
LINKAGE SECTION.
01 R PIC 9.
PROCEDURE DIVISION RETURNING R.
    MOVE 1 TO A
    MOVE 0 TO R
    GOBACK.
END FUNCTION PB8001E.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8001F.
OPTIONS.
    ARITHMETIC IS NATIVE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION PB8001E.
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
        WHEN PB8001E DISPLAY "4 NO"
        WHEN 4 / 7 DISPLAY "4 EQUAL"
        WHEN OTHER DISPLAY "4 OTHER"
    END-EVALUATE
    DISPLAY "4 A IS " A
    MOVE 4 TO A
    COMPUTE R = FUNCTION MAX(A / B PB8001E)
    DISPLAY "5 " R
    MOVE 4 TO A
    IF FUNCTION MAX(A / B PB8001E) = 4 / 7 DISPLAY "6 EQUAL" ELSE DISPLAY "6 OTHER" END-IF
    MOVE 4 TO A
    IF 4 / 7 = FUNCTION MAX(A / B PB8001E) + 0 DISPLAY "7 EQUAL" ELSE DISPLAY "7 OTHER" END-IF
    STOP RUN.
END PROGRAM PB8001F.
