*>--- conformance-case
*> id: type-keyword-of-no-format-of-the-function
*> rules: [2002-SR-8.4.2.2.2-6, 2014-SR-8.4.2.2.2-8, SR-8.4.3.2.3-8,
*>    AR-15.3-7, 2014-AR-15.3-6, 2002-AR-15.2-6]
*> flag: {kind: syntax, at: {from: 2002},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: type_keyword_of_no_format_of_the_function_control
*> source-format: free
*>---
*> §2023:8.4.3.2.3 SR8, §2014:8.4.2.2.2 SR8 and §2002:8.4.2.2.2 SR6, a
*> syntax rule: "Specific rules governing the number, class, category, and
*> type of argument-1 are given for intrinsic functions in the definition
*> of that intrinsic function".
*> §2023:15.3 (§2014:15.3, §2002:15.2) lists the types of argument;
*> Keyword: "A keyword shall be specified in accordance with the function
*> definition." The general format of NUMVAL-C (§2023:15.68.2,
*> §2014:15.63.1, §2002:15.55.1) ends in the keyword ANYCASE; LAST is a
*> reserved word and stands in no format of this function.
IDENTIFICATION DIVISION.
PROGRAM-ID. TYPKEYF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE E = FUNCTION NUMVAL-C("usd 12" "USD" LAST) *> <<
    DISPLAY E
    STOP RUN.
