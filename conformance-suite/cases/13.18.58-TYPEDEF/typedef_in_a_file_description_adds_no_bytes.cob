*>--- conformance-case
*> id: typedef_in_a_file_description_adds_no_bytes
*> rules: [2002-GR-13.16.56.3-2, 2014-GR-13.18.58.3-2, GR-13.18.58.4-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:13.18.58.4 GR2: "A type declaration has no storage associated with
*> it." The rule is GR2 of §2014:13.18.58.3 and §2002:13.16.56.3.
*> The record of F has three characters and the type nine. The second file
*> description reads six characters: with no storage for the type, the two
*> records of three are one record of it. A compiler that gives the type a
*> record area writes records of nine.
IDENTIFICATION DIVISION.
PROGRAM-ID. TYPEFILE.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "typefile.dat" ORGANIZATION SEQUENTIAL.
    SELECT G ASSIGN TO "typefile.dat" ORGANIZATION SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD  F.
01  T TYPEDEF PIC X(9).
01  FR PIC X(3).
FD  G.
01  GR PIC X(6).
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F
    MOVE "ABC" TO FR
    WRITE FR
    MOVE "DEF" TO FR
    WRITE FR
    CLOSE F
    OPEN INPUT G
    READ G AT END DISPLAY "NO RECORD" NOT AT END DISPLAY "[" GR "]" END-READ
    READ G AT END DISPLAY "NO MORE" NOT AT END DISPLAY "[" GR "]" END-READ
    CLOSE G
    STOP RUN.
