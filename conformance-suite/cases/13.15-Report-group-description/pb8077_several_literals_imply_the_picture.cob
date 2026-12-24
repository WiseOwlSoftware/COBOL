*>--- conformance-case
*> id: pb8077_several_literals_imply_the_picture
*> rules: [SR-13.15.3-14, 2002-SR-13.13.2-14, 2014-SR-13.15.2-14]
*> accept: {from: 2002}
*> output-file: {name: PB8077SL.TXT, expected: pb8077_several_literals.txt}
*> requires: [A.1-159, A.4.11]
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.15.3 SR14 (§2002:13.13.2 SR14, §2014:13.15.2 SR14): "The PICTURE clause may be omitted for an elementary item when an
*> alphanumeric, boolean or national literal ... is specified in the VALUE clause". The entry repeats and its VALUE clause gives each
*> repetition a literal, as in the standard's own example (§2023:D.20.6.2), which writes no PICTURE beside literals of four and
*> three characters. Each literal is printed whole at its column: "THIS" at 1, "DAY" at 6, "NEXT" at 11. An implementation that takes
*> the first literal's length, or the shortest, truncates one in the second line.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8077SL.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT R ASSIGN TO "PB8077SL.TXT"
        ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD R REPORT IS RP.
REPORT SECTION.
RD RP.
01 DL TYPE DETAIL.
   05 LINE PLUS 1.
      10 COLUMNS ARE 1, 6, 11 VALUES ARE "THIS" "DAY" "NEXT".
   05 LINE PLUS 1.
      10 COLUMNS ARE 1, 6, 11 VALUES ARE "A" "BCDE" "FG".
PROCEDURE DIVISION.
    OPEN OUTPUT R INITIATE RP GENERATE DL TERMINATE RP CLOSE R
    STOP RUN.
