*>--- conformance-case
*> id: dynamic_length_structure_adds_its_delimiter
*> rules: [GR-8.3.2.2.8-p1, 2014-GR-8.3.1.1.1.8-p1, GR-12.3.7.4-19,
*>    2014-GR-12.3.6.3-19]
*> accept: {from: 2014}
*> requires: [A.4.5]
*> source-format: free
*>---
*> §2023:8.3.2.2.8 (§2014:8.3.1.1.1.8): "A dynamic-length-structure-name specifies the physical layout of a
*> dynamic-length elementary item." DS-DELIM is DELIMITED, so "a delimiter shall directly follow the data", which is
*> "data of the length of an alphanumeric character in which all bit positions contain binary zeroes" (§2023:12.3.7.4
*> GR19, §2014:12.3.6.3 GR19). The record KK, AB has 2 + 2 characters and the delimiter, 5 bytes. The empty item has the
*> delimiter alone, so the record LL has 3. WR-FILE has no DEPENDING phrase, so the bytes of the record itself are
*> written (§2023:13.18.43.4 GR13 b), and the DEPENDING item of RD-FILE, which has the same record and the same file,
*> holds their number after each READ (GR15).
*> Fails if the structure is ignored: the numbers are then 4 and 2.
IDENTIFICATION DIVISION.
PROGRAM-ID. DLSDELIM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    DYNAMIC LENGTH STRUCTURE DS-DELIM IS DELIMITED.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT WR-FILE ASSIGN TO "dlsdelim.dat" ORGANIZATION IS SEQUENTIAL.
    SELECT RD-FILE ASSIGN TO "dlsdelim.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD WR-FILE RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS.
01 WR.
   05 WR-K PIC X(2).
   05 WR-D PIC X DYNAMIC LENGTH DS-DELIM LIMIT IS 5.
FD RD-FILE RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS DEPENDING ON L.
01 RR.
   05 RR-K PIC X(2).
   05 RR-D PIC X DYNAMIC LENGTH DS-DELIM LIMIT IS 5.
WORKING-STORAGE SECTION.
01 L PIC 9(2) VALUE 0.
01 L-ED PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT WR-FILE
    MOVE "KK" TO WR-K
    MOVE "AB" TO WR-D
    WRITE WR
    MOVE "LL" TO WR-K
    MOVE "" TO WR-D
    WRITE WR
    CLOSE WR-FILE
    OPEN INPUT RD-FILE
    PERFORM 2 TIMES
        MOVE 0 TO L
        READ RD-FILE
            AT END DISPLAY "AT END"
            NOT AT END
                MOVE L TO L-ED
                DISPLAY RR-K " [" RR-D "] " L-ED
        END-READ
    END-PERFORM
    CLOSE RD-FILE
    STOP RUN.
