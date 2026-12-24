*>--- conformance-case
*> id: pb9146_slice_into_fixed_length_formal
*> rules: [GR-14.8.2.3.2-L2.2, GR-14.2.3-8, 2014-SR-14.8.1.2.1-L2.2, 2002-SR-14.7.1.2.1-L2.2]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB9146. A reference-modified item is "an elementary data item without the JUSTIFIED clause" of its own length, and of
*> the class, category and usage of the item it is a part of (8.4.3.3.4 GR5 and GR6).
*> WiseOwl COBOL's reading (docs/conformance, D-RM1): the PICTURE clause of a slice is as many repetitions of the symbol of its
*> category as it has positions, so a slice conforms to an elementary formal parameter of its class, category, usage and length.
*> One rule for every activation: a function, a program with the NESTED phrase, a program-prototype and a method.
*> DERIVATION (X = "abcdefg" before each leg):
*>   F  X (3:2) and X (4:2), then Y (2:) and K (1:2), a slice of a numeric item, which is alphanumeric (GR6)
*>   S, P, M  the slices X (3:2) and X (4:2) share position 4 of X: "PQ" in the first makes the second "Qe" (14.2.3 GR8)
*>   M  Y (2:), a slice of a constant length, and X (6:2); T (2) (2:2) is "56" and T (J) (2:2) with J = 3 is "89"
IDENTIFICATION DIVISION.
PROGRAM-ID. N9146GP PROTOTYPE.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC X(2).
01 B PIC XX.
PROCEDURE DIVISION USING BY REFERENCE A B.
END PROGRAM N9146GP.
IDENTIFICATION DIVISION.
FUNCTION-ID. N9146GF.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC X(2).
01 B PIC XX.
01 R PIC 9.
PROCEDURE DIVISION USING BY REFERENCE A B RETURNING R.
    DISPLAY "F:" A "," B "|"
    MOVE 1 TO R
    GOBACK.
END FUNCTION N9146GF.
IDENTIFICATION DIVISION.
CLASS-ID. C9146G INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
FACTORY.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. MB.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC X(2).
01 B PIC XX.
PROCEDURE DIVISION USING BY REFERENCE A B.
    DISPLAY "M:" A "," B "|"
    MOVE "PQ" TO A
    DISPLAY "M:" A "," B "|".
END METHOD MB.
END FACTORY.
END CLASS C9146G.
IDENTIFICATION DIVISION.
PROGRAM-ID. N9146GM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION N9146GF
    PROGRAM N9146GP
    CLASS C9146G.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 2.
01 X PIC X(7) VALUE "abcdefg".
01 Y PIC X(3) VALUE "123".
01 K PIC 9(3) VALUE 456.
01 J PIC 9 VALUE 3.
01 TB VALUE "123456789".
   05 T PIC X(3) OCCURS 3.
01 R PIC 9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION N9146GF (X (3:2) X (4:2)) TO R
    MOVE FUNCTION N9146GF (Y (2:) K (1:2)) TO R
    CALL "N9146GS" AS NESTED USING X (3:2) X (4:2)
    DISPLAY "X=" X
    MOVE "abcdefg" TO X
    CALL N9146GP USING X (3:2) X (4:2)
    DISPLAY "X=" X
    MOVE "abcdefg" TO X
    INVOKE C9146G "MB" USING X (3:2) X (4:2)
    DISPLAY "X=" X
    MOVE "abcdefg" TO X
    INVOKE C9146G "MB" USING Y (2:) X (6:2)
    DISPLAY "Y=" Y
    INVOKE C9146G "MB" USING T (2) (2:2) T (J) (2:2)
    DISPLAY "T=" TB
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. N9146GS.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC X(2).
01 B PIC XX.
PROCEDURE DIVISION USING BY REFERENCE A B.
    DISPLAY "S:" A "," B "|"
    MOVE "PQ" TO A
    DISPLAY "S:" A "," B "|"
    GOBACK.
END PROGRAM N9146GS.
END PROGRAM N9146GM.
IDENTIFICATION DIVISION.
PROGRAM-ID. N9146GP.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC X(2).
01 B PIC XX.
PROCEDURE DIVISION USING BY REFERENCE A B.
    DISPLAY "P:" A "," B "|"
    MOVE "PQ" TO A
    DISPLAY "P:" A "," B "|"
    GOBACK.
END PROGRAM N9146GP.
