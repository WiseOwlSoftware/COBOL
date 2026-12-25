*>--- conformance-case
*> id: type_keyword_of_no_format_of_the_function_control
*> rules: [2002-SR-8.4.2.2.2-6, 2014-SR-8.4.2.2.2-8, SR-8.4.3.2.3-8,
*>    AR-15.3-7, 2014-AR-15.3-6, 2002-AR-15.2-6]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of type-keyword-of-no-format-of-the-function: the marked
*> line holds the nearest legal text. §2023:15.3 (§2014:15.3, §2002:15.2)
*> lists the types of argument; Keyword: "A keyword shall be specified in
*> accordance with the function definition." The general format of NUMVAL-C
*> (§2023:15.68.2, §2014:15.63.1, §2002:15.55.1) ends in the keyword
*> ANYCASE; LAST is a reserved word and stands in no format of this
*> function.
IDENTIFICATION DIVISION.
PROGRAM-ID. TYPKEYC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE E = FUNCTION NUMVAL-C("usd 12" "USD" ANYCASE) *> <<
    DISPLAY E
    STOP RUN.
