*>--- conformance-case
*> id: keyword-of-the-function-before-its-place
*> rules: [AR-15.3-7, 2014-AR-15.3-6, 2002-AR-15.2-6]
*> flag: {kind: syntax, at: {from: 2002},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: type_keyword_of_no_format_of_the_function_control
*> source-format: free
*>---
*> §2023:15.3 item 7 (§2014:15.3 item 6, §2002:15.2 item 6): "A keyword
*> shall be specified in accordance with the function definition." The
*> general format of NUMVAL-C (§2023:15.68.2, §2014:15.63.1, §2002:15.55.1)
*> has the keyword ANYCASE as its last argument, after argument-2; here it
*> stands before argument-2. Fails in a compiler that takes a keyword of
*> the function wherever it stands.
IDENTIFICATION DIVISION.
PROGRAM-ID. KEYPLACF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE E = FUNCTION NUMVAL-C("usd 12" ANYCASE "USD") *> <<
    DISPLAY E
    STOP RUN.
