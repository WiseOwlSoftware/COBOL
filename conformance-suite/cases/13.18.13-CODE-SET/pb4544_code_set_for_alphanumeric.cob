*>--- conformance-case
*> id: pb4544_code_set_for_alphanumeric
*> rules: [SR-13.18.13.3-1, SR-13.18.13.3-3, GR-13.18.13.4-2, FMT-13.18.13.2, 2014-SR-13.18.13.2-1, 2014-SR-13.18.13.2-3,
*>    2014-GR-13.18.13.3-2]
*> accept: {from: 2014}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4544, PB4613. Fails on the fault that record is of: CODE-SET FOR ALPHANUMERIC IS alphabet-name is refused
*> ("syntax error, unexpected FOR").
*> The program is legal and prints `[ABCD]`.
*> §2023:13.18.13.1: "The CODE-SET clause specifies the character code convention used to represent data on the external
*> media." The general format (§2023:13.18.13.2, checked: "FOR ALPHANUMERIC IS alphabet-name-1") offers `IS alphabet-name-1
*> [alphabet-name-2]` or one or both of `FOR ALPHANUMERIC IS alphabet-name-1` and `FOR NATIONAL IS alphabet-name-2`.
*> §2023:13.18.13.3 1): "Alphabet-name-1 shall reference an alphabet that defines an alphanumeric coded character set."
*> AL-STD is STANDARD-1.
*> §2023:13.18.13.3 3) a): "if alphabet-name-1 is specified, all elementary data items of all record description entries
*> associated with the file shall be described as usage display"; R1 is.
*> §2023:13.18.13.4 2): "the coded character set used to represent alphanumeric data on the storage medium is the one
*> referenced by alphabet-name-1"; the record is converted on WRITE and back on READ, so `[ABCD]` is displayed.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4544FN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET AL-STD IS STANDARD-1.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "cs1.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F1 CODE-SET FOR ALPHANUMERIC IS AL-STD.
01 R1 PIC X(4).
PROCEDURE DIVISION.
    OPEN OUTPUT F1
    MOVE "ABCD" TO R1
    WRITE R1
    CLOSE F1
    MOVE SPACES TO R1
    OPEN INPUT F1
    READ F1
    DISPLAY "[" R1 "]"
    CLOSE F1
    STOP RUN.
