*>--- conformance-case
*> id: pb4554_fd_external_as_literal
*> rules: [FMT-13.4.5.2, FMT-13.18.22.2, SR-13.18.22.3-1, GR-13.18.22.4-5, 2014-SR-13.18.22.2-1, 2014-GR-13.18.22.3-3]
*> accept: {from: 2014}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4554, PB4613. Fails on the fault that record is of: EXTERNAL AS literal in a file description entry is refused
*> ("unexpected AS, expecting EXTERNAL or GLOBAL").
*> The program is legal and prints `ABCD`.
*> §2023:13.4.5.2: "[ IS EXTERNAL [ AS literal-1 ] ]". The general format of the file description entry itself carries the
*> optional AS phrase.
*> §2023:13.18.22.2: "IS EXTERNAL [ AS literal-1 ]". The EXTERNAL clause has one general format, with an optional AS phrase.
*> §2023:13.18.22.3: "The EXTERNAL clause may be specified only in file description entries". Syntax rule 1 names the file
*> description entry first; syntax rule 3: "Literal-1 shall be an alphanumeric or national literal", which "EXTF1" is.
*> §2023:13.18.22.4: "Literal-1, if specified, is the name of the file connector or record that is externalized to the
*> operating environment." General rule 5 gives the AS phrase its meaning for a file connector.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4554FN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "ext1.dat"
        ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F1 IS EXTERNAL AS "EXTF1".
01 F1-REC PIC X(4).
WORKING-STORAGE SECTION.
PROCEDURE DIVISION.
    OPEN OUTPUT F1
    MOVE "ABCD" TO F1-REC
    WRITE F1-REC
    CLOSE F1
    OPEN INPUT F1
    READ F1
    DISPLAY F1-REC
    CLOSE F1
    STOP RUN.
