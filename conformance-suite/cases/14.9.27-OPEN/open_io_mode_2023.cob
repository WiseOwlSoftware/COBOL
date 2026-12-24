*>--- conformance-case
*> id: open_io_mode_2023
*> rules: [GR-14.9.27.4-16]
*> accept: {from: 2023}
*> requires: [A.3-31, A.3-32, A.3-35]
*> source-format: free
*> portable: unverified
*>---
*> §2023:14.9.27.4 GR16: "If the I-O phrase is specified, the file shall support the input and output statements that are
*> permitted for the organization of that file when opened in the I-O mode." and "The successful execution of an OPEN statement
*> with the I-O phrase sets the open mode of the file connector referenced by file-name-1 to open in the I-O mode."
*> After OPEN I-O the sequential file S takes READ and REWRITE, and the relative file R READ, REWRITE, WRITE, START and
*> DELETE; each has status 00, which it has in no other mode for all of them. Which files do not support those statements is
*> not in the text, so no file with status 37 is here.
*> Fails if one of the statements finds another open mode, or if a changed record is not in the file afterwards.
IDENTIFICATION DIVISION.
PROGRAM-ID. OPENIO23.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT S ASSIGN TO "openios.dat" FILE STATUS IS ST.
    SELECT R ASSIGN TO "openior.dat" ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC RELATIVE KEY IS K FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD S.
01 S-REC PIC X(3).
FD R.
01 R-REC PIC X(3).
WORKING-STORAGE SECTION.
01 ST PIC XX.
01 K PIC 99.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT S
    MOVE "old" TO S-REC WRITE S-REC
    CLOSE S
    OPEN OUTPUT R
    MOVE 1 TO K MOVE "one" TO R-REC WRITE R-REC
    MOVE 2 TO K MOVE "two" TO R-REC WRITE R-REC
    CLOSE R
    OPEN I-O S
    DISPLAY "OPEN S " ST
    READ S
    DISPLAY "READ " ST " " S-REC
    MOVE "new" TO S-REC
    REWRITE S-REC
    DISPLAY "REWRITE " ST
    CLOSE S
    OPEN INPUT S
    READ S
    DISPLAY "HOLDS " S-REC
    CLOSE S
    OPEN I-O R
    DISPLAY "OPEN R " ST
    MOVE 2 TO K
    READ R
    DISPLAY "READ " ST " " R-REC
    MOVE "TWO" TO R-REC
    REWRITE R-REC
    DISPLAY "REWRITE " ST
    MOVE 3 TO K
    MOVE "THR" TO R-REC
    WRITE R-REC
    DISPLAY "WRITE " ST
    MOVE 1 TO K
    DELETE R RECORD
    DISPLAY "DELETE " ST
    START R KEY IS NOT LESS THAN K
    DISPLAY "START " ST
    READ R NEXT RECORD
    DISPLAY "READ " ST " " R-REC
    READ R NEXT RECORD
    DISPLAY "READ " ST " " R-REC
    CLOSE R
    STOP RUN.
