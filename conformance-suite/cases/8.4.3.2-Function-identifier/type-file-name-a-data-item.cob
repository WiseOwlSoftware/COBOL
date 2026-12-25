*>--- conformance-case
*> id: type-file-name-a-data-item
*> rules: [SR-8.4.3.2.3-8, AR-15.3-4]
*> flag: {kind: syntax, at: {from: 2023},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: type_file_name_a_data_item_control
*> source-format: free
*>---
*> §2023:8.4.3.2.3 SR8, a syntax rule: "Specific rules governing the
*> number, class, category, and type of argument-1 are given for intrinsic
*> functions in the definition of that intrinsic function".
*> §2023:15.3 lists the types of argument; File-name: "The name of a file
*> connector shall be specified." The argument of EXCEPTION-FILE is of that
*> type alone (§2023:15.28.3 AR1), and X6 is a data item, though it holds
*> the name.
*> A file connector never accessed gives two spaces (§2023:15.28.4 RV2a).
IDENTIFICATION DIVISION.
PROGRAM-ID. TYPFILF.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FILE-A ASSIGN TO "typfil.dat".
DATA DIVISION.
FILE SECTION.
FD FILE-A.
01 REC-A PIC X(5).
WORKING-STORAGE SECTION.
01 X6 PIC X(6) VALUE "FILE-A".
01 R PIC X(4).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION EXCEPTION-FILE(X6) TO R *> <<
    DISPLAY "[" R "]"
    STOP RUN.
