*>--- conformance-case
*> id: type_file_name_a_data_item_control
*> rules: [SR-8.4.3.2.3-8, AR-15.3-4]
*> accept: {from: 2023}
*> source-format: free
*>---
*> The control of type-file-name-a-data-item: the marked line holds the
*> nearest legal text. §2023:15.3 lists the types of argument; File-name:
*> "The name of a file connector shall be specified." The argument of
*> EXCEPTION-FILE is of that type alone (§2023:15.28.3 AR1), and X6 is a
*> data item, though it holds the name.
IDENTIFICATION DIVISION.
PROGRAM-ID. TYPFILC.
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
    MOVE FUNCTION EXCEPTION-FILE(FILE-A) TO R *> <<
    DISPLAY "[" R "]"
    STOP RUN.
