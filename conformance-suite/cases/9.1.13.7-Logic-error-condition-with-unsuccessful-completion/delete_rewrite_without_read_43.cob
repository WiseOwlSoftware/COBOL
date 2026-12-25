*>--- conformance-case
*> id: delete_rewrite_without_read_43
*> rules: [GR-9.1.13.7-3, GR-14.9.10.4-2, GR-14.9.35.4-5, 2014-GR-9.1.12.6-3, 2014-GR-14.9.9.3-2, 2014-GR-14.9.33.3-4,
*>    2002-GR-9.1.12.6-3, 2002-GR-14.8.9.3-2, 2002-GR-14.8.33.3-4, GR-14.9.6.4-3]
*> accept: {from: 2002}
*> requires: [A.3-31, A.3-32, A.3-35, A.4.12]
*> source-format: free
*>---
*> §2014:9.1.12.6 GR3: "I-O status = 43. For a mass storage file in the sequential access mode, the last input-output
*> statement executed for the associated file through a file connector prior to the execution of a DELETE or REWRITE
*> statement through the same file connector was not a successfully executed READ statement."
*> The last statement is, in turn: the OPEN; a DELETE; a DELETE that was 43; a REWRITE; a READ that met the end of the file.
*> Each DELETE or REWRITE after one of them is 43, and each one directly after a successful READ is 00. The action after a
*> fatal status is the implementor's (§2014:9.1.12), so the USE procedure leaves by RESUME.
*> An unsuccessful DELETE or REWRITE changes no record, and neither statement moves the file position indicator
*> (§2014:14.9.33.3 GR12, GR14), so the READ after the first 43 returns record 1 and the last READs find the records that
*> the successful statements left: BBBB is deleted, CCCC is rewritten as DDDD.
IDENTIFICATION DIVISION.
PROGRAM-ID. NOREAD43.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "noread43.dat"
        ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
        FILE STATUS IS FS.
DATA DIVISION.
FILE SECTION.
FD F.
01 R PIC X(4).
WORKING-STORAGE SECTION.
01 FS PIC XX.
PROCEDURE DIVISION.
DECLARATIVES.
D1 SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
D1-P.
    DISPLAY "USE " FS
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN-S SECTION.
M1.
    OPEN OUTPUT F
    MOVE "AAAA" TO R
    WRITE R
    MOVE "BBBB" TO R
    WRITE R
    MOVE "CCCC" TO R
    WRITE R
    CLOSE F
    OPEN I-O F
    DISPLAY "DELETE AFTER OPEN"
    DELETE F RECORD
    PERFORM READ-ONE
    PERFORM READ-ONE
    DELETE F RECORD
    DISPLAY "DELETE " FS
    DISPLAY "DELETE AFTER DELETE"
    DELETE F RECORD
    DISPLAY "REWRITE AFTER DELETE"
    MOVE "XXXX" TO R
    REWRITE R
    PERFORM READ-ONE
    MOVE "DDDD" TO R
    REWRITE R
    DISPLAY "REWRITE " FS
    DISPLAY "REWRITE AFTER REWRITE"
    MOVE "XXXX" TO R
    REWRITE R
    PERFORM READ-ONE
    DISPLAY "DELETE AFTER AT END"
    DELETE F RECORD
    CLOSE F
    OPEN INPUT F
    PERFORM READ-ONE
    PERFORM READ-ONE
    PERFORM READ-ONE
    CLOSE F
    OPEN I-O F
    PERFORM READ-ONE
    PERFORM READ-ONE
    PERFORM READ-ONE
    DISPLAY "REWRITE AFTER AT END"
    MOVE "XXXX" TO R
    REWRITE R
    CLOSE F
    STOP RUN.
READ-ONE.
    READ F NEXT RECORD
        AT END DISPLAY "READ " FS
        NOT AT END DISPLAY "READ " FS " " R
    END-READ.
