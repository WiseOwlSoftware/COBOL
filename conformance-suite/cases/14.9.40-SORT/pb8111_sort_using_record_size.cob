*>--- conformance-case
*> id: pb8111_sort_using_record_size
*> rules: [2002-GR-14.8.36.3-11, 2014-GR-14.9.36.3-12, GR-14.9.40.4-12]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> Fails if a record outside the sizes of the sort file is accepted without the exception.
*> kb/Work PB8111. §2002:14.8.36.3 GR11 b), §2014:14.9.36.3 GR12 b), §2023:14.9.40.4 GR12 b): "If the size of the record read from the file
*> referenced by file-name-2 is larger than the largest record allowed in the file description entry for file-name-1, the
*> EC-SORT-MERGE-RELEASE exception condition is set to exist and the execution of the SORT statement is terminated", and for
*> a variable-length sort-merge file the same for a record smaller than the smallest. The size of the record read is the size
*> of the record in the file: the READ rule that truncates a longer record speaks of "the number of bytes in the record
*> that is read" (§2002:14.8.29.3 GR13, §2014:14.9.29.3 GR14, §2023:14.9.30.4 GR14), and the syntax rules already keep the described
*> maximum of a USING file within the sort-merge file's.
*> No statement is made about the state of a USING file after a terminated statement, so each statement has its own files.
*> The files are written through a description that allows 1 to 9 bytes. Each letter: a record of 9 bytes in the first
*> USING file against a variable-length SD (V) and a fixed-length SD (F); a record of 2 bytes against the
*> variable-length SD (S), and against the fixed-length SD (T), for which GR11 b) (GR12 b)) names no smallest record: the
*> record is released, "space filled on the right to that fixed length" (§2002:14.8.36.3 GR6, §2014:14.9.36.3 GR7,
*> §2023:14.9.40.4 GR7); records of 3 and 6 bytes, the smallest and the largest, which are released (K).
>>TURN EC-SORT-MERGE-RELEASE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8111S.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER.
    PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
SPECIAL-NAMES.
    ALPHABET SUITE-SEQUENCE IS STANDARD-1.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT W1 ASSIGN TO "sort8111a.dat".
    SELECT W2 ASSIGN TO "sort8111b.dat".
    SELECT W3 ASSIGN TO "sort8111c.dat".
    SELECT W4 ASSIGN TO "sort8111d.dat".
    SELECT V1 ASSIGN TO "sort8111a.dat".
    SELECT F1 ASSIGN TO "sort8111d.dat".
    SELECT S1 ASSIGN TO "sort8111b.dat".
    SELECT K1 ASSIGN TO "sort8111c.dat".
    SELECT T1 ASSIGN TO "sort8111e.dat".
    SELECT SV ASSIGN TO "sort8111v.tmp".
    SELECT SF ASSIGN TO "sort8111f.tmp".
DATA DIVISION.
FILE SECTION.
FD W1 RECORD IS VARYING IN SIZE FROM 1 TO 9 CHARACTERS DEPENDING ON LW.
01 W1-REC PIC X(9).
FD W2 RECORD IS VARYING IN SIZE FROM 1 TO 9 CHARACTERS DEPENDING ON LW.
01 W2-REC PIC X(9).
FD W3 RECORD IS VARYING IN SIZE FROM 1 TO 9 CHARACTERS DEPENDING ON LW.
01 W3-REC PIC X(9).
FD W4 RECORD IS VARYING IN SIZE FROM 1 TO 9 CHARACTERS DEPENDING ON LW.
01 W4-REC PIC X(9).
FD V1 RECORD IS VARYING IN SIZE FROM 3 TO 6 CHARACTERS.
01 V1-REC PIC X(6).
FD F1 RECORD IS VARYING IN SIZE FROM 3 TO 6 CHARACTERS.
01 F1-REC PIC X(6).
FD S1 RECORD IS VARYING IN SIZE FROM 3 TO 6 CHARACTERS.
01 S1-REC PIC X(6).
FD K1 RECORD IS VARYING IN SIZE FROM 3 TO 6 CHARACTERS.
01 K1-REC PIC X(6).
FD T1 RECORD IS VARYING IN SIZE FROM 1 TO 6 CHARACTERS DEPENDING ON LW.
01 T1-REC PIC X(6).
SD SV RECORD IS VARYING IN SIZE FROM 3 TO 6 CHARACTERS DEPENDING ON LV.
01 SV-REC.
   05 SV-K PIC XX.
   05 SV-D PIC X(4).
SD SF RECORD CONTAINS 6 CHARACTERS.
01 SF-REC.
   05 SF-K PIC XX.
   05 SF-D PIC X(4).
WORKING-STORAGE SECTION.
01 LW PIC 9.
01 LV PIC 9.
01 LV-S PIC X.
01 E PIC 9.
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
    USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-RELEASE.
H-P.
    DISPLAY "RELEASE-EC".
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    OPEN OUTPUT W1 W2 W3 W4.
    MOVE 6 TO LW. MOVE "AAAAAA" TO W1-REC. WRITE W1-REC.
    MOVE 9 TO LW. MOVE "CCCCCCCCC" TO W1-REC. WRITE W1-REC.
    MOVE 2 TO LW. MOVE "BB" TO W2-REC. WRITE W2-REC.
    MOVE 3 TO LW. MOVE "DDD" TO W3-REC. WRITE W3-REC.
    MOVE 6 TO LW. MOVE "EEEEEE" TO W3-REC. WRITE W3-REC.
    MOVE 9 TO LW. MOVE "FFFFFFFFF" TO W4-REC. WRITE W4-REC.
    CLOSE W1 W2 W3 W4.
    OPEN OUTPUT T1.
    MOVE 2 TO LW. MOVE "GG" TO T1-REC. WRITE T1-REC.
    CLOSE T1.
    DISPLAY "V". MOVE 0 TO E.
    SORT SV ASCENDING KEY SV-K USING V1 OUTPUT PROCEDURE OV.
    DISPLAY "F". MOVE 0 TO E.
    SORT SF ASCENDING KEY SF-K USING F1 OUTPUT PROCEDURE OF1.
    DISPLAY "S". MOVE 0 TO E.
    SORT SV ASCENDING KEY SV-K USING S1 OUTPUT PROCEDURE OV.
    DISPLAY "T". MOVE 0 TO E.
    SORT SF ASCENDING KEY SF-K USING T1 OUTPUT PROCEDURE OF1.
    DISPLAY "K". MOVE 0 TO E.
    SORT SV ASCENDING KEY SV-K USING K1 OUTPUT PROCEDURE OV.
    DISPLAY "END".
    STOP RUN.
OV SECTION.
OV-P.
    PERFORM UNTIL E = 1
        RETURN SV AT END MOVE 1 TO E
            NOT AT END MOVE LV TO LV-S DISPLAY "SV " LV-S " " SV-REC(1:LV)
        END-RETURN
    END-PERFORM.
OF1 SECTION.
OF1-P.
    PERFORM UNTIL E = 1
        RETURN SF AT END MOVE 1 TO E
            NOT AT END DISPLAY "SF " SF-REC "."
        END-RETURN
    END-PERFORM.
