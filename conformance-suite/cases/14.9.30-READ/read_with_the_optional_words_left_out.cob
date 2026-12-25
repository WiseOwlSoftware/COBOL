*>--- conformance-case
*> id: read_with_the_optional_words_left_out
*> rules: [2014-FMT-14.9.29.1, FMT-14.9.30.2]
*> accept: {from: 2014}
*> requires: [A.3-32, A.4.7]
*> source-format: free
*>---
*> §2014:14.9.29.1, §2023:14.9.30.2: WITH (before LOCK and NO LOCK), IS (of KEY), AT (of END) and KEY (of
*> INVALID) are optional words, in both formats. The file holds the keys 1 and 2.
*> 1, 2: the two records in sequence, the first by NOT END. 3: no next record, END. 4: the record of the key 1,
*> by NOT INVALID. 5: no record has the key 9, INVALID.
IDENTIFICATION DIVISION.
PROGRAM-ID. READOPTW.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "readoptw.dat"
        ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
        RECORD KEY IS K
        LOCK MODE IS MANUAL.
DATA DIVISION.
FILE SECTION.
FD F.
01 R.
   05 K PIC X.
   05 D PIC X(3).
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F
    MOVE "1one" TO R
    WRITE R INVALID KEY DISPLAY "W1 INVALID" END-WRITE
    MOVE "2two" TO R
    WRITE R INVALID KEY DISPLAY "W2 INVALID" END-WRITE
    CLOSE F
    OPEN I-O F
    READ F NEXT LOCK END DISPLAY "1 END" NOT END DISPLAY "1 " R END-READ
    READ F NEXT NO LOCK END DISPLAY "2 END" NOT END DISPLAY "2 " R END-READ
    READ F NEXT LOCK END DISPLAY "3 END" NOT END DISPLAY "3 " R END-READ
    MOVE "1xxx" TO R
    READ F LOCK KEY K INVALID DISPLAY "4 INVALID" NOT INVALID DISPLAY "4 " R END-READ
    MOVE "9xxx" TO R
    READ F NO LOCK KEY K INVALID DISPLAY "5 INVALID" NOT INVALID DISPLAY "5 " R END-READ
    CLOSE F
    STOP RUN.
