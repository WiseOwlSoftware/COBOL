*>--- conformance-case
*> id: same-area-file-in-two-sort-areas
*> rules: [SR-12.4.6.4.3-10, 2014-SR-12.4.6.2-10, 2002-SR-12.3.6.2-10]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: same-area-file-in-two-sort-areas-control
*> source-format: free
*>---
*> §2023:12.4.6.4.3 SR10: where a file-name is "specified in a file-area format SAME clause and in one or more
*> sort-merge-area format SAME clauses, all of the file-names specified in that file-area format SAME clause shall also
*> be specified in those sort-merge-area format SAME clause(s)". F1 and F2 are in one SAME AREA clause. The first
*> SAME SORT AREA clause names both; the second names F1 and not F2.
*> Fails if one clause that names both is taken as enough.
IDENTIFICATION DIVISION.
PROGRAM-ID. SAF2SA.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "saf2sa1.dat".
    SELECT F2 ASSIGN TO "saf2sa2.dat".
    SELECT S1 ASSIGN TO "saf2sa3.dat".
    SELECT S2 ASSIGN TO "saf2sa4.dat".
I-O-CONTROL.
    SAME AREA FOR F1 F2
    SAME SORT AREA FOR S1 F1 F2
    SAME SORT AREA FOR S2 F1. *> <<
DATA DIVISION.
FILE SECTION.
FD F1.
01 F1-REC PIC X(6).
FD F2.
01 F2-REC PIC X(6).
SD S1.
01 S1-REC PIC X(6).
SD S2.
01 S2-REC PIC X(6).
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
END PROGRAM SAF2SA.
