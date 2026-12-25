*>--- conformance-case
*> id: display-of-a-numeric-national-item
*> rules: [2014-AR-15.23.2-1, AR-15.26.3-1]
*> flag: {kind: syntax, at: {from: 2014},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: display_of_beside_a_numeric_national_item
*> source-format: free
*>---
*> §2014:8.4.2.2.2 SR8 and §2023:8.4.3.2.3 SR8, a syntax rule: "Specific
*> rules governing the number, class, category, and type of argument-1 are
*> given for intrinsic functions in the definition of that intrinsic
*> function".
*> §2014:15.23.2 AR1 and §2023:15.26.3 AR1: "Argument-1 shall be of class
*> national." NU is numeric by its PICTURE character-string, so its class is
*> numeric, whatever its usage (§2014:8.5.2.10, §2023:8.5.2.12).
*> Fails if the usage is asked for and not the class. 2002 has no such test:
*> §2002:8.5.2.7 puts an item of usage national in category national too.
IDENTIFICATION DIVISION.
PROGRAM-ID. DISPNUM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 NU PIC 9(3) USAGE NATIONAL VALUE 123.
01 NA PIC N(3) VALUE N"456".
01 X PIC X(3).
PROCEDURE DIVISION.
MAIN-P.
    IF NU = 123 DISPLAY "NUMERIC" ELSE DISPLAY "WRONG" END-IF
    MOVE FUNCTION DISPLAY-OF(NU) TO X *> <<
    DISPLAY X
    STOP RUN.
