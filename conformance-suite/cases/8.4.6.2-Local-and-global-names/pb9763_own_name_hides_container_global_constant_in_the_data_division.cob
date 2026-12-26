*>--- conformance-case
*> id: pb9763_own_name_hides_container_global_constant_in_the_data_division
*> rules: [GR-8.4.6.2.1-3, 2014-GR-8.4.5.1-3, 2002-GR-8.4.5.1-3]
*> accept: {from: 2002}
*> requires: [A.3-37, A.4.11]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB9763 - §2023:8.4.6.2.1 GR3 a) (§2014:8.4.5.1 GR3 a), §2002:8.4.5.1 GR3 a)): "If the name is declared in source element B, the item in
*> source element B is the referenced item."
*> The rule names no order, so a name
*> declared after the clause that uses it hides the containing program's too. PB9763LO declares the GLOBAL constants KL, KF and KW, each 5;
*> PB9763LI, contained in it, declares each word itself.
*>   KL is an item with the value 3, so the page body has 3 lines, and KF, an item with the value 2, is the footing. Each WRITE BEFORE 1
*>      adds 1 to LINAGE-COUNTER; the END-OF-PAGE condition exists when that takes it to the footing line or past the page. Four
*>      records take it from 1 to 2 (E), 3 (E), past the page to 1 (E) and 2 (E). A page of 5 lines gives 2 3 4 5.
*>   KW is a constant of PB9763LI with the value 2, declared after PIC X(KW) VALUE "ab": that item is [ab], not [ab   ].
*>   K1 is AS K2 + 1, and K2 is AS LENGTH OF LW with LW described after it, X(6): X(K1) has 7 positions.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9763LO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 KL CONSTANT IS GLOBAL AS 5.
01 KF CONSTANT IS GLOBAL AS 5.
01 KW CONSTANT IS GLOBAL AS 5.
PROCEDURE DIVISION.
    CALL "PB9763LI"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9763LI.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "PB9763LI.TXT".
DATA DIVISION.
FILE SECTION.
FD F LINAGE IS KL LINES WITH FOOTING AT KF.
01 FR PIC X(4).
WORKING-STORAGE SECTION.
01 A PIC X(KW) VALUE "ab".
01 B PIC X(K1).
01 KW CONSTANT AS 2.
01 K1 CONSTANT AS K2 + 1.
01 K2 CONSTANT AS LENGTH OF LW.
01 LW PIC X(6).
01 KL PIC 9 VALUE 3.
01 KF PIC 9 VALUE 2.
01 LC PIC 9.
PROCEDURE DIVISION.
    DISPLAY "[" A "] " FUNCTION LENGTH(B)
    OPEN OUTPUT F
    PERFORM 4 TIMES
        WRITE FR FROM "a" BEFORE ADVANCING 1 LINE
            AT END-OF-PAGE DISPLAY "E"
        END-WRITE
        MOVE LINAGE-COUNTER TO LC
        DISPLAY LC
    END-PERFORM
    CLOSE F
    EXIT PROGRAM.
END PROGRAM PB9763LI.
END PROGRAM PB9763LO.
