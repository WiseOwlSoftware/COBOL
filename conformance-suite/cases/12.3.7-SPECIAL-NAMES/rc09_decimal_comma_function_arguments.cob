*>--- conformance-case
*> id: rc09_decimal_comma_function_arguments
*> rules: [GR-12.3.7.4-14, 2002-GR-12.2.6.3-14,
*>    2014-GR-12.3.6.3-14]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:12.3.7.4 GR14 (§2002:12.2.6.3 GR14; §2014:12.3.6.3 GR14): under DECIMAL-POINT IS
*> COMMA a comma followed by a space separates the arguments of a function, a comma
*> between digits is the decimal separator of one argument, and NUMVAL reads the comma as
*> the decimal separator (§2023:15.68.3 AR4d).
IDENTIFICATION DIVISION.
PROGRAM-ID. RC09DPF.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    DECIMAL-POINT IS COMMA.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B PIC S9(5)V99 SIGN LEADING SEPARATE.
01 T REDEFINES B PIC X(8).
PROCEDURE DIVISION.
    COMPUTE B = FUNCTION MAX(1, 5, 2).
    DISPLAY T.
    COMPUTE B = FUNCTION MAX(1,5 1,25).
    DISPLAY T.
    COMPUTE B = FUNCTION NUMVAL("1234,5").
    DISPLAY T.
    STOP RUN.
