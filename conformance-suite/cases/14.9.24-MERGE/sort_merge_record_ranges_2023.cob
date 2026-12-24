*>--- conformance-case
*> id: sort_merge_record_ranges_2023
*> rules: [SR-14.9.24.3-3, SR-14.9.24.3-12, SR-14.9.40.3-5,
*>    SR-14.9.40.3-11]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> The variable-length arms of §2023:14.9.40.3 SR5 and SR11 and of §2023:14.9.24.3 SR3 and SR12. The records of file-name-1
*> run from 2 to 6 characters. SR5 and SR3: the file of the USING phrase "shall describe neither records smaller than the
*> smallest record nor larger than the largest record described for file-name-1": FIN and FIN2 run from 3 to 5. SR11 and
*> SR12: file-name-1 "shall describe neither records smaller than the smallest record nor larger than the largest record"
*> of the file of the GIVING phrase: FOUT runs from 1 to 8.
*> S shows the SORT, M the MERGE: each record's size, which RECORD ... DEPENDING ON gives after a READ, and its first three
*> characters.
*> Fails if the compiler refuses a range inside another, or if a record does not keep its size on the way through the sort
*> or merge file.
IDENTIFICATION DIVISION.
PROGRAM-ID. SMRANGES23.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER.
    PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
SPECIAL-NAMES.
    ALPHABET SUITE-SEQUENCE IS STANDARD-1.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FIN ASSIGN TO "smrng1.dat" ORGANIZATION IS SEQUENTIAL.
    SELECT FIN2 ASSIGN TO "smrng2.dat" ORGANIZATION IS SEQUENTIAL.
    SELECT FOUT ASSIGN TO "smrngo.dat" ORGANIZATION IS SEQUENTIAL.
    SELECT SW ASSIGN TO "smrng.tmp".
DATA DIVISION.
FILE SECTION.
FD FIN RECORD IS VARYING IN SIZE FROM 3 TO 5 CHARACTERS DEPENDING ON L-IN.
01 FIN-REC PIC X(5).
FD FIN2 RECORD IS VARYING IN SIZE FROM 3 TO 5 CHARACTERS DEPENDING ON L-IN.
01 FIN2-REC PIC X(5).
FD FOUT RECORD IS VARYING IN SIZE FROM 1 TO 8 CHARACTERS DEPENDING ON L-OUT.
01 FOUT-REC PIC X(8).
SD SW RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS.
01 SW-REC.
   05 SW-KEY PIC XX.
   05 SW-REST PIC X(4).
WORKING-STORAGE SECTION.
01 L-IN PIC 9.
01 L-OUT PIC 9.
01 L-SHOW PIC Z9.
01 VERB PIC X.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT FIN
    MOVE 3 TO L-IN MOVE "EEE" TO FIN-REC WRITE FIN-REC
    MOVE 5 TO L-IN MOVE "BBBBB" TO FIN-REC WRITE FIN-REC
    MOVE 4 TO L-IN MOVE "CCCC" TO FIN-REC WRITE FIN-REC
    CLOSE FIN
    SORT SW ON ASCENDING KEY SW-KEY USING FIN GIVING FOUT
    MOVE "S" TO VERB
    PERFORM SHOW-FOUT
    OPEN OUTPUT FIN FIN2
    MOVE 5 TO L-IN MOVE "AAAAA" TO FIN-REC WRITE FIN-REC
    MOVE 3 TO L-IN MOVE "DDD" TO FIN-REC WRITE FIN-REC
    MOVE 4 TO L-IN MOVE "BBBB" TO FIN2-REC WRITE FIN2-REC
    CLOSE FIN FIN2
    MERGE SW ON ASCENDING KEY SW-KEY USING FIN FIN2 GIVING FOUT
    MOVE "M" TO VERB
    PERFORM SHOW-FOUT
    STOP RUN.
SHOW-FOUT.
    OPEN INPUT FOUT
    PERFORM 3 TIMES
        READ FOUT
            AT END DISPLAY VERB " NO RECORD"
            NOT AT END
                MOVE L-OUT TO L-SHOW
                DISPLAY VERB L-SHOW " " FOUT-REC (1:3)
        END-READ
    END-PERFORM
    CLOSE FOUT.
