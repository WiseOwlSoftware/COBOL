*>--- conformance-case
*> id: record_key_behind_a_shorter_record_of_fixed_length
*> rules: [SR-12.4.5.12.3-4, 2014-SR-12.4.4.11.2-4, 2002-SR-12.3.4.12.2-4,
*>    2002-GR-12.3.4.12.3-4, 2014-GR-12.4.4.11.3-4, GR-12.4.5.12.4-4]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:12.4.5.12.3 SR4 holds "If the indexed file contains variable-length records". RECORD CONTAINS 20 CHARACTERS "is
*> used to specify fixed-length records" (§2023:13.18.43.4 GR6), so the key K at 15 and 16 is legal, though the record
*> description R1 has 10 bytes. The program writes two records and reads the second by its key.
*> Fails if the key is measured against the shortest record description of every indexed file.
IDENTIFICATION DIVISION.
PROGRAM-ID. M12KFX.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "M12KFX.DAT" ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
        RECORD KEY IS K.
DATA DIVISION.
FILE SECTION.
FD F RECORD CONTAINS 20 CHARACTERS.
01 R1 PIC X(10).
01 R2.
    05 H PIC X(14).
    05 K PIC X(2).
    05 T PIC X(4).
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F
    MOVE "FIRST         AAONE" TO R2
    WRITE R2
    MOVE "SECOND        BBTWO" TO R2
    WRITE R2
    CLOSE F
    OPEN INPUT F
    MOVE SPACES TO R2
    MOVE "BB" TO K
    READ F KEY IS K
        INVALID KEY DISPLAY "NO RECORD"
        NOT INVALID KEY DISPLAY "KEY " K " " T " " R1
    END-READ
    CLOSE F
    STOP RUN.
