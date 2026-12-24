*>--- conformance-case
*> id: suite23_file_status_item_updated
*> rules: [GR-12.4.5.8.4-1]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:12.4.5.8.4 GR1: "If the FILE STATUS clause is specified, the data item referenced by data-name-1 is updated
*> to contain the value of the I-O status for the file connector referenced by the subject of the entry when the I-O
*> status associated with that file connector is updated as a result of an input-output statement." "NOTE 1 In the
*> case where a file-name is global and data-name-1 is not, data-name-1 is updated by references to file-name in
*> contained programs even though data-name-1 is a local name. NOTE 2 While a programmer can alter the value of the
*> FILE STATUS data item, this does not alter the state of the file. Consequently for example, if a sequential read
*> produced the file status '10' and the value '00' was then moved to the file status data item, a second read
*> would not be successful."
*> OPEN, WRITE, CLOSE and READ each put 00 in the item, over the "??" moved before; the at end condition puts 10
*> there. The contained program S23FSTC reads the global file and has an item ST of its own: that item keeps its
*> value and the ST of the containing program receives the status. After the 10 the program moves 00 to ST; the next READ is
*> unsuccessful with 46 (§2023:9.1.13.7), and the USE procedure shows it and ends the run unit.
*> Fails if a statement does not update the item, if a statement of a contained program updates the local item or none,
*> or if the value moved to ST makes the last READ successful.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23FSTA.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "S23FSTA.DAT" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F IS GLOBAL.
01 F-REC PIC X(2).
WORKING-STORAGE SECTION.
01 ST PIC XX VALUE "??".
PROCEDURE DIVISION.
DECLARATIVES.
USE-S SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
USE-P.
    DISPLAY "AFTER 00 WAS MOVED TO THE ITEM: " ST
    STOP RUN.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    OPEN OUTPUT F
    DISPLAY "OPEN  " ST
    MOVE "??" TO ST
    MOVE "R1" TO F-REC
    WRITE F-REC
    DISPLAY "WRITE " ST
    MOVE "R2" TO F-REC
    WRITE F-REC
    MOVE "??" TO ST
    CLOSE F
    DISPLAY "CLOSE " ST
    OPEN INPUT F
    MOVE "??" TO ST
    READ F AT END DISPLAY "AT END" END-READ
    DISPLAY "READ  " ST " " F-REC
    MOVE "??" TO ST
    CALL "S23FSTC"
    DISPLAY "READ IN THE CONTAINED PROGRAM " ST
    READ F AT END DISPLAY "AT END" END-READ
    DISPLAY "READ  " ST
    MOVE "00" TO ST
    READ F
    DISPLAY "THE READ WAS SUCCESSFUL " ST
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23FSTC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ST PIC XX VALUE "LO".
PROCEDURE DIVISION.
SUB-P.
    READ F AT END DISPLAY "AT END" END-READ
    DISPLAY "LOCAL ITEM " ST " " F-REC
    GOBACK.
END PROGRAM S23FSTC.
END PROGRAM S23FSTA.
