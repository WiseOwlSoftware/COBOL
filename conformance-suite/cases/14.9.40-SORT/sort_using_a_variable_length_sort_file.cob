*>--- conformance-case
*> id: sort_using_a_variable_length_sort_file
*> rules: [2002-GR-14.8.36.3-6, 2014-GR-14.9.36.3-7, GR-14.9.40.4-7]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.40.4 GR7 (§2014:14.9.36.3 GR7, §2002:14.8.36.3 GR6): a shorter record of a USING file is space filled where
*> the sort file "contains only fixed-length records". SV has records of 2 to 6 bytes, so none is filled: "the size of any
*> record released to file-name-1 is the size of that record when it was read from file-name-2, regardless of the content of
*> the data item referenced by the DEPENDING ON phrase" (§2002:14.8.36.3 GR11 b)). After a RETURN that item, L, has "the
*> number of bytes in the record just read" (the RECORD clause, GR15). U3 has a record of 3 bytes and U5 one of 5, and L
*> is 6 before the SORT. A compiler that fills each record to the largest size of the sort file gives 6 and 6.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRTVARS.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT U3 ASSIGN TO "srtvars3.dat".
    SELECT U5 ASSIGN TO "srtvars5.dat".
    SELECT SV ASSIGN TO "srtvarss.tmp".
DATA DIVISION.
FILE SECTION.
FD U3.
01 U3-R PIC X(3).
FD U5.
01 U5-R PIC X(5).
SD SV RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS DEPENDING ON L.
01 SV-R.
   05 SV-K PIC 9.
   05 SV-A PIC X(5).
WORKING-STORAGE SECTION.
01 L PIC 9 VALUE 6.
01 L-E PIC X.
01 EOF PIC X VALUE "N".
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT U3
    MOVE "2BB" TO U3-R
    WRITE U3-R
    CLOSE U3
    OPEN OUTPUT U5
    MOVE "1AAAA" TO U5-R
    WRITE U5-R
    CLOSE U5
    SORT SV ON ASCENDING KEY SV-K
        USING U3 U5
        OUTPUT PROCEDURE IS SHOW-P
    STOP RUN.
SHOW-P.
    PERFORM UNTIL EOF = "Y"
        RETURN SV
            AT END MOVE "Y" TO EOF
            NOT AT END
                MOVE L TO L-E
                DISPLAY L-E " " SV-K (1:1)
        END-RETURN
    END-PERFORM.
