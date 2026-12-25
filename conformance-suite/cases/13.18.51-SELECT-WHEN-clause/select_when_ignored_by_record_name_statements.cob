*>--- conformance-case
*> id: select_when_ignored_by_record_name_statements
*> rules: [2014-GR-13.18.51.3-2, GR-13.18.51.4-2]
*> accept: {from: 2014}
*> requires: [A.3-27, A.3-32, A.3-35, A.4.8, A.4.12, A.4.13]
*> source-format: free
*>---
*> §2023:13.18.51.4 GR2: "SELECT WHEN clauses of record description entries
*> specified in the file section have no effect for statements other than
*> READ statements, REWRITE statements with the FILE phrase, and WRITE
*> statements with the FILE phrase" The rule is §2014:13.18.51.3 GR2.
*> No condition of the file is true for the key Z. WRITE and REWRITE of the
*> record-name do not use the conditions and are successful, status 00;
*> with the FILE phrase the same record has no description to select,
*> status 45. A compiler that evaluates the conditions for each statement
*> gives 45 three times.
IDENTIFICATION DIVISION.
PROGRAM-ID. SWNOEFF.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET STD IS STANDARD-1.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "swnoeff.dat" ORGANIZATION SEQUENTIAL FILE STATUS FS.
DATA DIVISION.
FILE SECTION.
FD  F CODE-SET IS STD.
01  FR SELECT WHEN IS-A.
    05  K PIC X.
        88  IS-A VALUE "A".
    05  T PIC X(3).
WORKING-STORAGE SECTION.
01  FS PIC XX.
01  W PIC X(4) VALUE "Zzzz".
PROCEDURE DIVISION.
DECLARATIVES.
F-ERR SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
F-ERR-P.
    DISPLAY "UNSUCCESSFUL " FS
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    OPEN OUTPUT F
    MOVE "Azzz" TO FR
    WRITE FR
    MOVE "Zone" TO FR
    WRITE FR
    DISPLAY "WRITE RECORD " FS
    DISPLAY "WRITE FILE"
    WRITE FILE F FROM W
    CLOSE F
    OPEN I-O F
    READ F AT END DISPLAY "NO RECORD" END-READ
    DISPLAY "READ " FS
    MOVE "Ztwo" TO FR
    REWRITE FR
    DISPLAY "REWRITE RECORD " FS
    CLOSE F
    STOP RUN.
