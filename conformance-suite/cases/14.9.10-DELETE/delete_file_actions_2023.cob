*>--- conformance-case
*> id: delete_file_actions_2023
*> rules: [GR-14.9.10.4-13, GR-14.9.10.4-20]
*> accept: {from: 2023}
*> requires: [A.3-31, A.4.12]
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.10.4 GR13: "If the file is open the I-O status value in the file connector referenced by file-name-1 is set to
*> '41'." GR20: "If the execution of the DELETE FILE statement is successful, the file is deleted if it exists or no action
*> takes place if the mass storage file does not exist", with "Either I-O status value '00' or '05'"; with the ON EXCEPTION
*> phrase "any applicable exception processing statements are not executed and control is transferred to the
*> imperative-statement-3", and without it they are executed.
*> P has the phrase and U has not, both on the open file; the USE procedure tells of itself. D1 deletes the closed file, D2
*> finds none, and OPEN INPUT of the OPTIONAL file has 05, so D1 did delete it.
*> Fails if the open file is deleted, if P executes the USE procedure or U does not, or if D1 leaves the file.
IDENTIFICATION DIVISION.
PROGRAM-ID. DELFACT23.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT OPTIONAL F ASSIGN TO "delfact.dat" FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F.
01 F-REC PIC X(4).
WORKING-STORAGE SECTION.
01 ST PIC XX.
PROCEDURE DIVISION.
DECLARATIVES.
D-F SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
D-F-P.
    DISPLAY "USE " ST.
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    OPEN OUTPUT F
    MOVE "DATA" TO F-REC
    WRITE F-REC
    DELETE FILE F
        ON EXCEPTION DISPLAY "P " ST
        NOT ON EXCEPTION DISPLAY "P DELETED"
    END-DELETE
    DELETE FILE F
    DISPLAY "U " ST
    CLOSE F
    DELETE FILE F
        ON EXCEPTION DISPLAY "D1 EXCEPTION " ST
        NOT ON EXCEPTION DISPLAY "D1 " ST
    END-DELETE
    DELETE FILE F
    DISPLAY "D2 " ST
    OPEN INPUT F
    DISPLAY "OPEN " ST
    CLOSE F
    STOP RUN.
