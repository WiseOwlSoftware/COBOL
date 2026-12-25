*>--- conformance-case
*> id: infinite_operands_in_sign_conditions
*> rules: [GR-8.8.1.5.3-p1, GR-8.8.1.5.1-p3, 2014-GR-8.8.1.5.2-p1, 2014-GR-8.8.1.5-p3]
*> accept: {from: 2014}
*> requires: [A.3-3, A.3-17, A.3-46, A.4.12]
*> source-format: free
*>---
*> kb/Work PB9790. §2023:8.8.1.5.3 (§2014:8.8.1.5.2): addition, subtraction, multiplication and division are ISO/IEC 60559's, whose Clause 6 is
*> the arithmetic of infinities, and an infinity is a value of the decimal128 format, so its conversion raises no condition.
*> A sign condition may hold the infinity: §2023:14.6.13.2 GR3 (§2014:14.6.12.2 GR3) sets EC-DATA-NOT-FINITE unless "a sending item is
*> referenced in a sign condition". Checking for it is on, and for EC-DATA-INCOMPATIBLE and EC-SIZE, and the declarative names what exists.
*> - infinity - 1, infinity * 2 and infinity / 3 are positive, 1 - infinity, infinity * -2 and infinity / -3 negative, and 3 / infinity is zero.
*>   An implementation that calls the operand too large names EC-SIZE-OVERFLOW; one that saturates it gives 3 / infinity a sign.
*> - the sum of infinity + 1 and -infinity * 2 is an invalid operation, also between two results: "the EC-DATA-INCOMPATIBLE exception
*>   condition is set to exist" (§2023:8.8.1.5.1 p3, §2014:8.8.1.5 p3). The declarative resumes at the next statement, so neither branch runs.
>>TURN EC-DATA-INCOMPATIBLE EC-DATA-NOT-FINITE EC-SIZE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. INFSIGNS.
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
    DISPLAY "SUBTRACTION"
    IF F - 1 IS POSITIVE DISPLAY "  POSITIVE" ELSE DISPLAY "  NOT POSITIVE" END-IF
    IF 1 - F IS NEGATIVE DISPLAY "  NEGATIVE" ELSE DISPLAY "  NOT NEGATIVE" END-IF
    DISPLAY "MULTIPLICATION"
    IF F * 2 IS POSITIVE DISPLAY "  POSITIVE" ELSE DISPLAY "  NOT POSITIVE" END-IF
    IF F * -2 IS NEGATIVE DISPLAY "  NEGATIVE" ELSE DISPLAY "  NOT NEGATIVE" END-IF
    DISPLAY "DIVISION"
    IF F / 3 IS POSITIVE DISPLAY "  POSITIVE" ELSE DISPLAY "  NOT POSITIVE" END-IF
    IF F / -3 IS NEGATIVE DISPLAY "  NEGATIVE" ELSE DISPLAY "  NOT NEGATIVE" END-IF
    IF 3 / F IS ZERO DISPLAY "  ZERO" ELSE DISPLAY "  NOT ZERO" END-IF
    DISPLAY "RESULTS"
    IF (F + 1) - (F * 2) IS ZERO DISPLAY "  ZERO" ELSE DISPLAY "  NOT ZERO" END-IF
    STOP RUN.
