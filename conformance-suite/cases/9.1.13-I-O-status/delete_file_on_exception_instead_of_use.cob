*>--- conformance-case
*> id: delete_file_on_exception_instead_of_use
*> rules: [GR-9.1.12-p1, GR-9.1.13.1-p5]
*> accept: {from: 2023}
*> requires: [A.3-31, A.4.7]
*> source-format: free
*>---
*> §2023:9.1.13.1: "If the statement is a DELETE FILE statement with the ON EXCEPTION
*> phrase specified, then the only exception processing statements to be executed are
*> those specified within the ON EXCEPTION phrase." §2023:9.1.12 p1: the applicable
*> exception processing statements "are the default that happen when the explicit
*> phrases AT END, AT EOP, AT END-OF-PAGE, ON EXCEPTION, or INVALID KEY are not
*> specified or applicable."
*> G holds the physical file open, so each DELETE FILE statement of F has the file sharing
*> conflict condition and the I-O status 62 (§2023:14.9.10.4 GR15), whose exception
*> condition is nonfatal. The first statement has the ON EXCEPTION phrase: the phrase runs
*> and the USE procedure does not. The second has none: the USE procedure runs. After each
*> of them control goes on after the DELETE FILE statement.
*> Fails if the USE procedure runs at the first statement, if the phrase does not, or if
*> nothing runs at the second.
IDENTIFICATION DIVISION.
PROGRAM-ID. DELFPHR.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "delfphr.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST
        SHARING WITH ALL OTHER LOCK MODE IS MANUAL.
    SELECT G ASSIGN TO "delfphr.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS GST
        SHARING WITH ALL OTHER LOCK MODE IS MANUAL.
DATA DIVISION.
FILE SECTION.
FD F.
01 F-REC PIC X(4).
FD G.
01 G-REC PIC X(4).
WORKING-STORAGE SECTION.
01 ST PIC XX.
01 GST PIC XX.
PROCEDURE DIVISION.
DECLARATIVES.
U-S SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
U-P.
    DISPLAY "USE " ST.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    OPEN OUTPUT G
    DISPLAY "OPEN " GST
    DELETE FILE F
        ON EXCEPTION DISPLAY "PHRASE " ST
        NOT ON EXCEPTION DISPLAY "SUCCESSFUL " ST
    END-DELETE
    DISPLAY "SECOND"
    DELETE FILE F
    DISPLAY "THIRD"
    CLOSE G
    DELETE FILE F
        ON EXCEPTION DISPLAY "PHRASE " ST
        NOT ON EXCEPTION DISPLAY "SUCCESSFUL " ST
    END-DELETE
    STOP RUN.
