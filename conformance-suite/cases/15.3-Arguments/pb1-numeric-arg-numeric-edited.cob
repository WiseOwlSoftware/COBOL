*>--- conformance-case
*> id: pb1-numeric-arg-numeric-edited
*> rules: [AR-15.3-10, AR-15.7.3-1, GR-8.5.2.1-T2.7, 2014-GR-8.5.2-T3.6,
*>    2014-AR-15.3-9, 2002-AR-15.2-9]
*> flag: {kind: syntax, at: {from: 2002},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: numeric_arg_numeric_edited_control
*> source-format: free
*>---
*> ISO 8.5.2.1 Table 2 - NUMERIC-EDITED sits under class ALPHANUMERIC when its usage is display. So a
*> PIC ZZ9.99 item is NOT of class numeric however numeric it looks, and 15.7.3 rule 1 excludes it from
*> FUNCTION ABS. This is the row of Table 2 most easily read the other way, and reading it the other way
*> would silently admit exactly the operand the rule excludes - hence its own fixture.
*> §2023:15.3 (§2014:15.3, §2002:15.2), numeric: "An arithmetic expression or a numeric data item shall be specified."
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB1NUMARGEDITED.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC ZZ9.99.
01 R PIC S9(6)V99.
PROCEDURE DIVISION.
MAIN.
    MOVE 12.34 TO E.
    COMPUTE R = FUNCTION ABS(E). *> <<
    MOVE R TO E.
    DISPLAY E.
    STOP RUN.
