*>--- conformance-case
*> id: variable-length-type-declaration-as-argument
*> rules: [2014-SR-8.4.2.2.2-8, SR-8.4.3.2.3-8, AR-15.3-p4,
*>    2014-AR-15.3-p4]
*> flag: {kind: syntax, at: {from: 2014},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: variable_length_type_declaration_as_argument_control
*> requires: [A.4.5]
*> source-format: free
*>---
*> §2023:8.4.3.2.3 SR8 and §2014:8.4.2.2.2 SR8, a syntax rule: "Specific
*> rules governing the number, class, category, and type of argument-1 are
*> given for intrinsic functions in the definition of that intrinsic
*> function".
*> §2023:15.3 p4 (§2014:15.3 p4) is part of them: "If any function permits
*> a type declaration as an argument, the type declaration shall not
*> describe a variable-length group." TV holds a dynamic-length elementary
*> item, so it describes one.
IDENTIFICATION DIVISION.
PROGRAM-ID. ARGVLTF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 TV TYPEDEF.
    05 TV1 PIC X(3).
    05 TV2 PIC X DYNAMIC LENGTH LIMIT IS 9.
01 TF TYPEDEF.
    05 TF1 PIC X(3).
    05 TF2 PIC X(9).
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION LENGTH(TV) TO E *> <<
    DISPLAY E
    STOP RUN.
