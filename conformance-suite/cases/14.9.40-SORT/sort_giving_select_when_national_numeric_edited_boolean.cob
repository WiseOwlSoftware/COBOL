*>--- conformance-case
*> id: sort_giving_select_when_national_numeric_edited_boolean
*> rules: [2002-GR-14.8.36.3-15, 2014-GR-14.9.36.3-16, GR-14.9.40.4-16]
*> accept: {from: 2002}
*> requires: [A.3-27, A.4.8, A.4.13]
*> source-format: free
*>---
*> §2023:14.9.40.4 GR16 b) (§2014:14.9.36.3 GR16 b), §2002:14.8.36.3 GR15 b)): a record shorter than the
*> fixed-length records of the GIVING file is filled; with several record descriptions that "include a SELECT WHEN
*> clause, the rules of the SELECT WHEN clause are applied to the record to select its description. When the record
*> is described as a national data item or as an elementary data item of usage national and of category numeric,
*> numeric-edited, or boolean, the record is filled with national space characters."
*> Each GIVING file has two record descriptions of four national characters. The sort record 10 does not satisfy the
*> condition-name of the first, a group that is not national, and falls to OTHER, an elementary item of usage
*> national whose category is numeric in FN, numeric-edited in FE and boolean in FB. A CODE-SET clause has the
*> SELECT WHEN clauses evaluated (§2002:13.16.49.3 GR1). The sort record has two national characters, so the last two
*> of the record read back are the fill, national spaces.
*> A compiler that gives the national fill only to a selected data item of class national, or takes the first
*> description, displays WRONG FILL, for FN, FE or FB by the category it forgets.
IDENTIFICATION DIVISION.
PROGRAM-ID. SGSELNUM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET OWN-SET IS NATIVE.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SF ASSIGN TO "sgsel.srt".
    SELECT FN ASSIGN TO "sgsel1.dat" ORGANIZATION IS SEQUENTIAL.
    SELECT FNR ASSIGN TO "sgsel1.dat" ORGANIZATION IS SEQUENTIAL.
    SELECT FE ASSIGN TO "sgsel2.dat" ORGANIZATION IS SEQUENTIAL.
    SELECT FER ASSIGN TO "sgsel2.dat" ORGANIZATION IS SEQUENTIAL.
    SELECT FB ASSIGN TO "sgsel3.dat" ORGANIZATION IS SEQUENTIAL.
    SELECT FBR ASSIGN TO "sgsel3.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
SD SF.
01 SR PIC N(2).
FD FN CODE-SET IS OWN-SET.
01 FN-G SELECT WHEN FN-TEXT.
    05 FN-K PIC N(2).
        88 FN-TEXT VALUE N"CC".
    05 FN-F PIC N(2).
01 FN-E PIC 9(4) USAGE NATIONAL SELECT WHEN OTHER.
FD FNR.
01 FNR-R PIC N(4).
FD FE CODE-SET IS OWN-SET.
01 FE-G SELECT WHEN FE-TEXT.
    05 FE-K PIC N(2).
        88 FE-TEXT VALUE N"CC".
    05 FE-F PIC N(2).
01 FE-E PIC Z(3)9 USAGE NATIONAL SELECT WHEN OTHER.
FD FER.
01 FER-R PIC N(4).
FD FB CODE-SET IS OWN-SET.
01 FB-G SELECT WHEN FB-TEXT.
    05 FB-K PIC N(2).
        88 FB-TEXT VALUE N"CC".
    05 FB-F PIC N(2).
01 FB-E PIC 1(4) USAGE NATIONAL SELECT WHEN OTHER.
FD FBR.
01 FBR-R PIC N(4).
WORKING-STORAGE SECTION.
01 W-R PIC N(4).
01 W-G REDEFINES W-R.
    05 W-K PIC N(2).
    05 W-F PIC N(2).
PROCEDURE DIVISION.
MAIN SECTION.
MAIN-P.
    SORT SF ON ASCENDING KEY SR
        INPUT PROCEDURE IS LOAD-IT
        GIVING FN FE FB
    DISPLAY "NUMERIC"
    OPEN INPUT FNR
    READ FNR INTO W-R AT END MOVE N"NONE" TO W-R END-READ
    PERFORM SHOW-FILL
    CLOSE FNR
    DISPLAY "NUMERIC-EDITED"
    OPEN INPUT FER
    READ FER INTO W-R AT END MOVE N"NONE" TO W-R END-READ
    PERFORM SHOW-FILL
    CLOSE FER
    DISPLAY "BOOLEAN"
    OPEN INPUT FBR
    READ FBR INTO W-R AT END MOVE N"NONE" TO W-R END-READ
    PERFORM SHOW-FILL
    CLOSE FBR
    STOP RUN.
SHOW-FILL.
    IF W-K = N"10"
        IF W-F (1:1) = N" " AND W-F (2:1) = N" "
            DISPLAY "  NATIONAL SPACES"
        ELSE
            DISPLAY "  WRONG FILL"
        END-IF
    ELSE
        DISPLAY "  WRONG RECORD"
    END-IF.
LOAD-IT SECTION.
LOAD-P.
    MOVE N"10" TO SR
    RELEASE SR.
