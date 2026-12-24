*>--- conformance-case
*> id: suite23_status_39_of_delete_file
*> rules: [GR-9.1.13.6-7, GR-14.9.10.4-18]
*> accept: {from: 2023}
*> requires: [A.3-31]
*> source-format: free
*>---
*> §2023:9.1.13.6: "I-O status = 39. The OPEN or DELETE FILE statement is unsuccessful because a conflict has
*> been detected between the fixed file attributes and the attributes specified for that file in the source
*> unit."
*> FI is created as an indexed file, FR describes the same physical file as a relative one, a conflict in the
*> primary attribute (§2023:9.1.6). Which attributes a DELETE FILE statement validates is the implementor's
*> (§2023:14.9.10.4 GR19), so the conflict may stay undetected and the file be deleted; if the statement is
*> unsuccessful because of it, the status is 39 and no other (GR18), and the file is still there. The program
*> accepts these two outcomes and no mixture of them. 39 is a fatal status, so the ON EXCEPTION phrase ends the
*> run unit. The first line shows that a DELETE FILE with the file's own attributes has no conflict.
*> suite23_status_39_or_not_validated shows the OPEN statement.
*> Fails if the conflict sets another status than 39 (OTHER and that status), or if attributes that agree are
*> refused.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23DF39.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FI ASSIGN TO "S23DF39.DAT" ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
        RECORD KEY IS I-KEY FILE STATUS IS ST.
    SELECT FR ASSIGN TO "S23DF39.DAT" ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
        FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD FI.
01 I-REC.
    05 I-KEY PIC X(3).
    05 I-TXT PIC X(3).
FD FR.
01 R-REC PIC X(9).
WORKING-STORAGE SECTION.
01 ST PIC XX VALUE "??".
PROCEDURE DIVISION.
MAIN-P.
    PERFORM CREATE-P
    DELETE FILE FI ON EXCEPTION DISPLAY "REFUSED" END-DELETE
    DISPLAY "SAME ATTRIBUTES " ST
    PERFORM CREATE-P
    DELETE FILE FR
        ON EXCEPTION
            IF ST = "39"
                MOVE "??" TO ST
                OPEN INPUT FI
                IF ST = "00" DISPLAY "39 AND STILL THERE, OR 00"
                ELSE DISPLAY "39 AND NOT THERE" END-IF
            ELSE
                DISPLAY "OTHER " ST
            END-IF
            STOP RUN
    END-DELETE
    IF ST = "00" DISPLAY "39 AND STILL THERE, OR 00"
    ELSE DISPLAY "OTHER " ST END-IF
    STOP RUN.
CREATE-P.
    OPEN OUTPUT FI
    MOVE "KEYTXT" TO I-REC
    WRITE I-REC INVALID KEY DISPLAY "NOT WRITTEN" END-WRITE
    CLOSE FI.
