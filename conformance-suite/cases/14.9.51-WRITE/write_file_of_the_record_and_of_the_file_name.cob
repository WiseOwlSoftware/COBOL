*>--- conformance-case
*> id: write_file_of_the_record_and_of_the_file_name
*> rules: [SR-14.9.51.3-1, 2014-SR-14.9.47.2-1, 2002-SR-14.8.47.2-1]
*> accept: {from: 2002}
*> requires: [A.4.13]
*> source-format: free
*>---
*> §2023:14.9.51.3 SR1 (§2014:14.9.47.2 SR1, §2002:14.8.47.2 SR1): "The write
*> file is the file referenced by file-name-1 or by the file-name associated
*> with record-name-1."
*> Two files are open. A-REC belongs to FA and B-REC to FB, and each file is
*> also written by its name. So FA holds ONE and FOUR and FB holds TWO and
*> THREE. A compiler that takes another file for one of the four statements
*> moves a record to the other file.
IDENTIFICATION DIVISION.
PROGRAM-ID. WRTWOF.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FA ASSIGN TO "wrtwofa.dat" ORGANIZATION IS SEQUENTIAL.
    SELECT FB ASSIGN TO "wrtwofb.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD FA.
01 A-REC PIC X(5).
FD FB.
01 B-REC PIC X(5).
WORKING-STORAGE SECTION.
01 SW PIC X VALUE "N".
01 T1 PIC X(5) VALUE "ONE".
01 T2 PIC X(5) VALUE "TWO".
01 T3 PIC X(5) VALUE "THREE".
01 T4 PIC X(5) VALUE "FOUR".
PROCEDURE DIVISION.
M-1.
    OPEN OUTPUT FA FB
    WRITE A-REC FROM T1
    WRITE FILE FB FROM T2
    WRITE B-REC FROM T3
    WRITE FILE FA FROM T4
    CLOSE FA FB
    OPEN INPUT FA FB
    PERFORM UNTIL SW = "Y"
        READ FA AT END MOVE "Y" TO SW
            NOT AT END DISPLAY "FA " A-REC
        END-READ
    END-PERFORM
    MOVE "N" TO SW
    PERFORM UNTIL SW = "Y"
        READ FB AT END MOVE "Y" TO SW
            NOT AT END DISPLAY "FB " B-REC
        END-READ
    END-PERFORM
    CLOSE FA FB
    STOP RUN.
