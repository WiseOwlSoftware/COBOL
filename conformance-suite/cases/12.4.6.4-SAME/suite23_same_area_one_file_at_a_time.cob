*>--- conformance-case
*> id: suite23_same_area_one_file_at_a_time
*> rules: [GR-12.4.6.4.4-1]
*> accept: {from: 2023}
*> requires: [A.3-34]
*> source-format: free
*> portable: unverified
*>---
*> §2023:12.4.6.4.4 GR1: "A file-area format SAME clause specifies that two or more files referenced by file-name-1,
*> file-name-2 are to use the same memory area during processing. The area being shared includes all storage areas
*> assigned to the files referenced by file-name-1, file-name-2. No more than one of these files may be in the open mode
*> at a given time."
*> Three files share their area, and one at a time is open. Each is written and closed before the next one is
*> opened, and A is extended after B and C have used the area. Each then gives its own records back: what the other
*> files left in the area is in none of them.
*> Fails if a file that is closed loses a record to the next user of the area, or if a record of another file is
*> read from the area.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23SAME.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FA ASSIGN TO "S23SAMEA.DAT" ORGANIZATION IS SEQUENTIAL.
    SELECT FB ASSIGN TO "S23SAMEB.DAT" ORGANIZATION IS SEQUENTIAL.
    SELECT FC ASSIGN TO "S23SAMEC.DAT" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM RELATIVE KEY IS NUM.
I-O-CONTROL.
    SAME AREA FOR FA FB FC.
DATA DIVISION.
FILE SECTION.
FD FA.
01 A-REC PIC X(2).
FD FB.
01 B-REC PIC X(5).
FD FC.
01 C-REC PIC X(3).
WORKING-STORAGE SECTION.
01 NUM PIC 9 VALUE 1.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT FA
    MOVE "A1" TO A-REC
    WRITE A-REC
    CLOSE FA
    OPEN OUTPUT FB
    MOVE "B1BBB" TO B-REC
    WRITE B-REC
    MOVE "B2BBB" TO B-REC
    WRITE B-REC
    CLOSE FB
    OPEN OUTPUT FC
    MOVE "C1C" TO C-REC
    WRITE C-REC INVALID KEY DISPLAY "REFUSED" END-WRITE
    CLOSE FC
    OPEN EXTEND FA
    MOVE "A2" TO A-REC
    WRITE A-REC
    CLOSE FA
    OPEN INPUT FC
    READ FC INVALID KEY MOVE "???" TO C-REC END-READ
    DISPLAY C-REC
    CLOSE FC
    OPEN INPUT FA
    PERFORM 2 TIMES
        READ FA AT END MOVE "??" TO A-REC END-READ
        DISPLAY A-REC
    END-PERFORM
    READ FA AT END DISPLAY "END OF A" END-READ
    CLOSE FA
    OPEN INPUT FB
    PERFORM 2 TIMES
        READ FB AT END MOVE "?????" TO B-REC END-READ
        DISPLAY B-REC
    END-PERFORM
    READ FB AT END DISPLAY "END OF B" END-READ
    CLOSE FB
    STOP RUN.
