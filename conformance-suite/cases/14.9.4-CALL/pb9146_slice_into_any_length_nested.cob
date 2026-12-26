*>--- conformance-case
*> id: pb9146_slice_into_any_length_nested
*> rules: [SR-14.9.4.3-25, GR-13.18.2.4-1, 2014-SR-14.9.4.2-25, 2014-GR-13.18.2.3-1,
*>    2002-GR-13.16.2.3-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> kb/Work PB9146. A reference-modified item is "an elementary data item without the JUSTIFIED clause" of its own length, and of
*> the class, category and usage of the item it is a part of (8.4.3.3.4 GR5 and GR6).
*> For a formal parameter described with the ANY LENGTH clause, "its length is considered to match the length of the
*> corresponding argument" (14.8.2.3.2), and the item is "treated as though there were n repetitions of the picture symbol"
*> (13.18.2.4 GR1 b)), n being the length of the argument: here the length of the slice.
*> The formal parameter is the argument (14.2.3 GR8), so what the program moves to it is stored in the slice and nowhere else.
*> DERIVATION (X = "abcdefg", N = 2): X (3:2) is "cd" and X (6:N) is "fg". "PQ" replaces "cd", and "R" with a space replaces "fg".
IDENTIFICATION DIVISION.
PROGRAM-ID. N9146CM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 2.
01 X PIC X(7) VALUE "abcdefg".
PROCEDURE DIVISION.
MAIN-P.
    CALL "N9146CS" AS NESTED USING X (3:2) X (6:N)
    DISPLAY "X=" X "|"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. N9146CS.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC X ANY LENGTH.
01 B PIC X ANY LENGTH.
PROCEDURE DIVISION USING BY REFERENCE A B.
    DISPLAY "S:" A "|" B "|"
    MOVE "PQ" TO A
    MOVE "R" TO B
    GOBACK.
END PROGRAM N9146CS.
END PROGRAM N9146CM.
