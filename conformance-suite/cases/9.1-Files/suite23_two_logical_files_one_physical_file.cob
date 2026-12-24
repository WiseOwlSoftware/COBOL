*>--- conformance-case
*> id: suite23_two_logical_files_one_physical_file
*> rules: [GR-9.1.1-p5, GR-9.1.4-p1]
*> accept: {from: 2023}
*> requires: [A.3-32, A.3-34, A.3-35]
*> source-format: free
*> portable: unverified
*>---
*> §2023:9.1.1: "For each file connector there is one associated logical file that is referenced by the
*> file-name that refers to that file connector, even though there may be several logical files associated
*> with one physical file." §2023:9.1.4: "A file connector is open when its open mode is either input,
*> output, i-o, or extend. When a file connector is open, it is the linkage between the logical file and
*> the physical file."
*> LA and LB are two logical files of one physical file. Each of the four open modes is used, by the one or
*> the other: LA writes AAA in the output mode, LB adds BBB in the extend mode, LA reads AAA and rewrites it
*> as CCC in the i-o mode, LB reads both in the input mode.
*> Fails if a file-name has a physical file of its own (LB does not find AAA or CCC), or if an open mode does
*> not link the two files (a record is missing).
IDENTIFICATION DIVISION.
PROGRAM-ID. S23LOGF.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT LA ASSIGN TO "S23LOGF.DAT" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST-A.
    SELECT LB ASSIGN TO "S23LOGF.DAT" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST-B.
DATA DIVISION.
FILE SECTION.
FD LA.
01 LA-REC PIC X(3).
FD LB.
01 LB-REC PIC X(3).
WORKING-STORAGE SECTION.
01 ST-A PIC XX VALUE "??".
01 ST-B PIC XX VALUE "??".
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT LA
    MOVE "AAA" TO LA-REC
    WRITE LA-REC
    DISPLAY "OUTPUT " ST-A
    CLOSE LA
    OPEN EXTEND LB
    MOVE "BBB" TO LB-REC
    WRITE LB-REC
    DISPLAY "EXTEND " ST-B
    CLOSE LB
    OPEN I-O LA
    READ LA AT END DISPLAY "LA IS EMPTY" END-READ
    DISPLAY "I-O    " LA-REC
    MOVE "CCC" TO LA-REC
    REWRITE LA-REC
    DISPLAY "I-O    " ST-A
    CLOSE LA
    OPEN INPUT LB
    PERFORM 3 TIMES
        READ LB
            AT END DISPLAY "INPUT  END " ST-B
            NOT AT END DISPLAY "INPUT  " LB-REC
        END-READ
    END-PERFORM
    CLOSE LB
    STOP RUN.
