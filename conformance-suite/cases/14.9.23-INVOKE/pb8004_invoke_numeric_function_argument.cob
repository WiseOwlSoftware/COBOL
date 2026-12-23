*>--- conformance-case
*> id: pb8004_invoke_numeric_function_argument
*> rules: [GR-14.9.23.4-6, GR-14.2.3-9, 2014-GR-14.2.3-9,
*>    2002-GR-14.1.3-9]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.2.3 GR9 (§2014:14.2.3 GR9, §2002:14.1.3 GR9): for a method, the allocated record is "a data item with the same description and the same
*> number of bytes as the formal parameter" and the argument is moved to it by "a COMPUTE statement without the ROUNDED phrase" when the formal
*> parameter is numeric, "otherwise, a MOVE statement". For a formal parameter described with the ANY LENGTH clause it has the length of the argument.
*> The argument is a numeric or integer function's value, passed by content:
*> 1. 20 decimals to a numeric-edited parameter of 20 decimals; 2. to a numeric one;
*> 3. an integer of 33 digits to an alphanumeric parameter of 40 positions; the leading digits are the ones a shorter item would lose.
*> Why it can fail: the function's value is first put in an item of the compiler's choice, with fewer digits than the formal parameter.
IDENTIFICATION DIVISION.
CLASS-ID. PB8004A INHERITS BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    CLASS PB8004A.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. SHOW-EDITED.
DATA DIVISION.
LINKAGE SECTION.
01 E PIC 9.9(20).
PROCEDURE DIVISION USING BY REFERENCE E.
    DISPLAY "1 " E
    GOBACK.
END METHOD SHOW-EDITED.
IDENTIFICATION DIVISION.
METHOD-ID. SHOW-NUMERIC.
DATA DIVISION.
LINKAGE SECTION.
01 E PIC 9V9(20).
PROCEDURE DIVISION USING BY REFERENCE E.
    IF E = 0.12345678901234567891 DISPLAY "2 EQUAL" ELSE DISPLAY "2 OTHER" END-IF
    GOBACK.
END METHOD SHOW-NUMERIC.
IDENTIFICATION DIVISION.
METHOD-ID. SHOW-TEXT.
DATA DIVISION.
LINKAGE SECTION.
01 E PIC X(40).
PROCEDURE DIVISION USING BY REFERENCE E.
    DISPLAY "3 " E "!"
    GOBACK.
END METHOD SHOW-TEXT.
END OBJECT.
END CLASS PB8004A.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8004B.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS PB8004A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O OBJECT REFERENCE PB8004A.
01 N PIC 9(30)V9 VALUE 123456789012345678901234567890.5.
PROCEDURE DIVISION.
MAIN.
    INVOKE PB8004A "NEW" RETURNING O
    INVOKE O "SHOW-EDITED" USING BY CONTENT FUNCTION NUMVAL("0.12345678901234567891")
    INVOKE O "SHOW-NUMERIC" USING BY CONTENT FUNCTION NUMVAL("0.12345678901234567891")
    INVOKE O "SHOW-TEXT" USING BY CONTENT FUNCTION INTEGER(N * 1000)
    STOP RUN.
END PROGRAM PB8004B.
