*>--- conformance-case
*> id: pb4598_relative_rewrite_new_length
*> rules: [GR-14.9.35.4-21, GR-13.18.43.4-13, GR-13.18.43.4-15, 2014-GR-14.9.33.3-20, 2014-GR-13.18.43.3-13,
*>    2014-GR-13.18.43.3-15]
*> accept: {from: 2014}
*> requires: [A.3-32, A.3-35]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4598, PB4613. Fails on the fault that record is of: RELATIVE file, variable-length records: REWRITE never
*> updates the record-size word, so the rewritten record keeps the old length (WRITE LN 2 "AB", REWRITE LN 6 "CDEFGH", READ
*> gives LN=02; ISO requires LN=06).
*> The program prints `REWRITE 00` and then `READ 00 LN=06`, with REC beginning `CDEFGH`. The standard does not fix REC's
*> last two bytes (both implementations leave spaces), so the `[CDEFGH ]` text in the observed line is not itself the defect.
*> §2023:14.9.35.4 21): "For a file accessed in either random or dynamic access mode, the operating environment logically
*> replaces the record identified by the relative key data item specified for file-name-1"; the record that replaces it is
*> the one REWRITE releases (§2023:14.9.35.4 4), checked: "The successful execution of the REWRITE statement releases a
*> logical record to the operating environment").
*> §2023:13.18.43.4 13) and 13) a): "During the execution of a RELEASE, REWRITE, or WRITE statement, the number of bytes in
*> the record is determined by the following conditions: a) If data-name-1 is specified, by the content of the data item
*> referenced by data-name-1." LN is 6 at the REWRITE, so the released record is 6 bytes.
*> §2023:14.9.35.4 18), under RELATIVE AND INDEXED FILES: "The number of bytes in the record referenced by identifier-1, the
*> runtime representation of literal-1, or the record referenced by record-name-1 may differ from the number of bytes in the
*> record being replaced." Only a record sequential file requires equal lengths (§2023:14.9.35.4 16), checked: "For a record
*> sequential file, if the number of bytes ...").
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4598FN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "varrw.dat"
        ORGANIZATION IS RELATIVE
        ACCESS MODE IS RANDOM
        RELATIVE KEY IS RK
        FILE STATUS IS FS.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 8 CHARACTERS
     DEPENDING ON LN.
01 REC PIC X(8).
WORKING-STORAGE SECTION.
01 RK PIC 9(2) VALUE 0.
01 FS PIC XX VALUE SPACES.
01 LN PIC 9(2) VALUE 0.
PROCEDURE DIVISION.
    OPEN OUTPUT F
    MOVE 1 TO RK MOVE 2 TO LN MOVE "AB" TO REC WRITE REC
    CLOSE F
    OPEN I-O F
    MOVE 1 TO RK
    MOVE 6 TO LN MOVE "CDEFGH" TO REC
    REWRITE REC
    DISPLAY "REWRITE " FS
    CLOSE F
    OPEN INPUT F
    MOVE 1 TO RK MOVE 0 TO LN MOVE SPACES TO REC
    READ F
    DISPLAY "READ " FS " LN=" LN " [" REC (1:6) "]"
    CLOSE F
    STOP RUN.
