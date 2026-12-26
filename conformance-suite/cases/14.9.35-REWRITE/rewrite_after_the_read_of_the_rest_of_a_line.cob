*>--- conformance-case
*> id: rewrite_after_the_read_of_the_rest_of_a_line
*> rules: [GR-14.9.35.4-17]
*> accept: {from: 2023}
*> requires: [A.3-32, A.3-35, A.4.12]
*> source-format: free
*>---
*> §2023:14.9.35.4 GR17 a): "If the execution of the preceding READ statement results in only part of the record being
*> transferred to the record area, the execution of the REWRITE statement is unsuccessful and the I-O status in the rewrite
*> file connector is set to '44'." §2023:9.1.13.7 item 4 d): 44 where the I-O status '06' occurred while executing a read on
*> the record.
*> The line has eight characters and the record area five. The first READ transfers ABCDE (06) and the second FGH, the rest:
*> that is a part of the record too, so the REWRITE after it gives 44 and the line stays. The next line, read as a whole, is
*> replaced. 44 is a fatal status: the USE procedure goes on with RESUME AT NEXT STATEMENT.
*> Fails if REWRITE is refused only while a part of the line is still unread, or if the last part of the line is replaced.
IDENTIFICATION DIVISION.
PROGRAM-ID. RWREST.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT L ASSIGN TO "rwrest.txt" ORGANIZATION IS LINE SEQUENTIAL.
    SELECT S ASSIGN TO "rwrest.txt" ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS SS.
DATA DIVISION.
FILE SECTION.
FD L.
01 L-REC PIC X(12).
FD S.
01 S-REC PIC X(5).
WORKING-STORAGE SECTION.
01 SS PIC XX.
PROCEDURE DIVISION.
DECLARATIVES.
U-S SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON S.
U-P.
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    OPEN OUTPUT L
    MOVE "ABCDEFGH" TO L-REC
    WRITE L-REC
    MOVE "12345" TO L-REC
    WRITE L-REC
    CLOSE L
    OPEN I-O S
    READ S
    DISPLAY "FIRST PART " SS " " S-REC
    READ S
    DISPLAY "THE REST " SS " " S-REC
    MOVE "XYZ" TO S-REC
    REWRITE S-REC
    DISPLAY "REWRITE OF THE REST " SS
    READ S
    DISPLAY "NEXT LINE " SS " " S-REC
    MOVE "VWXYZ" TO S-REC
    REWRITE S-REC
    DISPLAY "REWRITE OF A LINE " SS
    CLOSE S
    OPEN INPUT L
    READ L
    DISPLAY "LINE 1 " L-REC
    READ L
    DISPLAY "LINE 2 " L-REC
    CLOSE L
    STOP RUN.
