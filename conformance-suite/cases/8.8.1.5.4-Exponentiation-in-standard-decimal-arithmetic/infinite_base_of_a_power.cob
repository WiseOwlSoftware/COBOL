*>--- conformance-case
*> id: infinite_base_of_a_power
*> rules: [GR-8.8.1.5.4-1, GR-8.8.1.5.4-2, GR-8.8.1.5.4-3, 2014-GR-8.8.1.5.3-2, 2014-GR-8.8.1.5.3-3]
*> accept: {from: 2014}
*> requires: [A.3-3, A.3-17, A.3-46, A.4.12]
*> source-format: free
*>---
*> kb/Work PB9790. §2023:8.8.1.5.4 (§2014:8.8.1.5.3) gives a power its equivalent expression, evaluated by the rules of ISO/IEC 60559, for an
*> infinite base too. With F the infinity:
*> - GR1: F ** 0 is 1, so F ** 0 - 1 is zero;
*> - GR2a: (- F) ** 1 is - F, negative;
*> - GR2b, c and d are products, whose signs make (- F) ** 3 negative and F ** 2, (- F) ** 2 and (- F) ** 4 positive;
*> - GR3: F ** -2 is 1 / infinity, which is zero;
*> - F ** 2 - F ** 3 is infinity - infinity, the invalid operation: EC-DATA-INCOMPATIBLE (§2023:8.8.1.5.1 p3, §2014:8.8.1.5 p3), whose declarative
*>   resumes at the next statement, so neither branch runs.
*> Each power stands in a sign condition, where an infinity is no EC-DATA-NOT-FINITE (§2023:14.6.13.2 GR3, §2014:14.6.12.2 GR3). Checking for it
*> is on, and for EC-SIZE: the declarative would name either.
>>TURN EC-DATA-INCOMPATIBLE EC-DATA-NOT-FINITE EC-SIZE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. INFPOWER.
OPTIONS.
    ARITHMETIC IS STANDARD-DECIMAL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 F USAGE FLOAT-BINARY-64.
PROCEDURE DIVISION.
DECLARATIVES.
D-EC SECTION.
    USE AFTER EXCEPTION CONDITION EC-ALL.
D-EC-P.
    DISPLAY "  " FUNCTION TRIM (FUNCTION EXCEPTION-STATUS)
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    SET CONTENT OF F TO FLOAT-INFINITY
    DISPLAY "F ** 0 - 1"
    IF F ** 0 - 1 IS ZERO DISPLAY "  ZERO" ELSE DISPLAY "  NOT ZERO" END-IF
    DISPLAY "(- F) ** 1"
    IF (- F) ** 1 IS NEGATIVE DISPLAY "  NEGATIVE" ELSE DISPLAY "  NOT NEGATIVE" END-IF
    DISPLAY "F ** 2"
    IF F ** 2 IS POSITIVE DISPLAY "  POSITIVE" ELSE DISPLAY "  NOT POSITIVE" END-IF
    DISPLAY "(- F) ** 2"
    IF (- F) ** 2 IS POSITIVE DISPLAY "  POSITIVE" ELSE DISPLAY "  NOT POSITIVE" END-IF
    DISPLAY "(- F) ** 3"
    IF (- F) ** 3 IS NEGATIVE DISPLAY "  NEGATIVE" ELSE DISPLAY "  NOT NEGATIVE" END-IF
    DISPLAY "(- F) ** 4"
    IF (- F) ** 4 IS POSITIVE DISPLAY "  POSITIVE" ELSE DISPLAY "  NOT POSITIVE" END-IF
    DISPLAY "F ** -2"
    IF F ** -2 IS ZERO DISPLAY "  ZERO" ELSE DISPLAY "  NOT ZERO" END-IF
    DISPLAY "F ** 2 - F ** 3"
    IF F ** 2 - F ** 3 IS ZERO DISPLAY "  ZERO" ELSE DISPLAY "  NOT ZERO" END-IF
    STOP RUN.
