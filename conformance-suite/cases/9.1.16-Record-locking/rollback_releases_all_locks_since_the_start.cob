*>--- conformance-case
*> id: rollback_releases_all_locks_since_the_start
*> rules: [GR-9.1.16-p8, GR-9.1.18.4-p1]
*> accept: {from: 2023}
*> requires: [A.3-6, A.3-32, A.3-35, A.4.3, A.4.7]
*> source-format: free
*>---
*> §2023:9.1.16: "A ROLLBACK statement releases all record locks for files subject to commit and rollback issued since the
*> last successful COMMIT statement or, if no COMMIT statements had been executed, the start of the run unit."
*> No COMMIT is executed. F1, the file subject to commit and rollback, reads the records 1 and 3 and holds a lock on each:
*> F2, another file connector of the same file, gets the I-O status 51 for both. After the ROLLBACK it reads both. A
*> ROLLBACK that releases the last lock alone, or the locks since a COMMIT alone, leaves a 51.
IDENTIFICATION DIVISION.
PROGRAM-ID. RBALLS.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
  SELECT F1 ASSIGN TO "rballs.dat" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM RELATIVE KEY IS K1
    SHARING WITH ALL OTHER FILE STATUS IS S1.
  SELECT F2 ASSIGN TO "rballs.dat" ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM RELATIVE KEY IS K2
    SHARING WITH ALL OTHER LOCK MODE IS MANUAL FILE STATUS IS S2.
I-O-CONTROL.
  APPLY COMMIT ON F1.
DATA DIVISION.
FILE SECTION.
FD F1 BLOCK CONTAINS 1 RECORDS.
01 R1 PIC X(5).
FD F2 BLOCK CONTAINS 1 RECORDS.
01 R2 PIC X(5).
WORKING-STORAGE SECTION.
01 K1 PIC 9(4).
01 K2 PIC 9(4).
01 S1 PIC XX.
01 S2 PIC XX.
PROCEDURE DIVISION.
MAIN-P.
  OPEN OUTPUT F2
  MOVE 1 TO K2 MOVE "AAAAA" TO R2 WRITE R2
  MOVE 2 TO K2 MOVE "BBBBB" TO R2 WRITE R2
  MOVE 3 TO K2 MOVE "CCCCC" TO R2 WRITE R2
  CLOSE F2
  OPEN I-O F1
  OPEN INPUT F2
  MOVE 1 TO K1 READ F1
  DISPLAY "F1 READS 1 " S1
  MOVE 3 TO K1 READ F1
  DISPLAY "F1 READS 3 " S1
  MOVE 1 TO K2 READ F2
  DISPLAY "F2 READS 1 " S2
  MOVE 3 TO K2 READ F2
  DISPLAY "F2 READS 3 " S2
  ROLLBACK
  MOVE 1 TO K2 READ F2
  DISPLAY "FREE 1 " S2 " " R2
  MOVE 3 TO K2 READ F2
  DISPLAY "FREE 3 " S2 " " R2
  CLOSE F2
  STOP RUN.
END PROGRAM RBALLS.
