*>--- conformance-case
*> id: SR-12_4_6_4_3-8
*> rules: [SR-12.4.6.4.3-8]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:12.4.6.4.3 SR8: "At least one file-name specified in a sort-merge-area format SAME clause shall represent a sort
*> or merge file."
*> The clause names one sort file, SORT-A, as its second file-name, between two files that are none: one is enough,
*> and its place in the clause is free. SORT-A is then sorted, from and into files that the clause does not name
*> (§2023:14.9.40.3 SR10). The refused side, a clause
*> without a sort or merge file, is shown by the flag test pb1087-same-sort-area-without-sort-file.
*> Fails if the clause is refused because another file-name is not that of a sort file, or because the first one is
*> not, or if a record is lost.
IDENTIFICATION DIVISION.
PROGRAM-ID. SAMESORT.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SORT-A ASSIGN TO "SORTA".
    SELECT F-1 ASSIGN TO "WORKF3" ORGANIZATION IS SEQUENTIAL.
    SELECT F-2 ASSIGN TO "WORKF4" ORGANIZATION IS SEQUENTIAL.
    SELECT IN-FILE ASSIGN TO "WORKF1" ORGANIZATION IS SEQUENTIAL.
    SELECT OUT-FILE ASSIGN TO "WORKF2" ORGANIZATION IS SEQUENTIAL.
I-O-CONTROL.
    SAME SORT AREA FOR F-1 SORT-A F-2.
DATA DIVISION.
FILE SECTION.
SD SORT-A.
01 REC-A PIC 9(3).
FD F-1.
01 REC-1 PIC X(3).
FD F-2.
01 REC-2 PIC X(3).
FD IN-FILE.
01 IN-REC PIC X(3).
FD OUT-FILE.
01 OUT-REC PIC X(3).
PROCEDURE DIVISION.
MAIN-PARA.
    OPEN OUTPUT IN-FILE
    MOVE "300" TO IN-REC
    WRITE IN-REC
    MOVE "100" TO IN-REC
    WRITE IN-REC
    MOVE "200" TO IN-REC
    WRITE IN-REC
    CLOSE IN-FILE
    SORT SORT-A ON ASCENDING KEY REC-A USING IN-FILE GIVING OUT-FILE
    OPEN INPUT OUT-FILE
    PERFORM 3 TIMES
        READ OUT-FILE AT END MOVE "???" TO OUT-REC END-READ
        DISPLAY OUT-REC
    END-PERFORM
    CLOSE OUT-FILE
    STOP RUN.
