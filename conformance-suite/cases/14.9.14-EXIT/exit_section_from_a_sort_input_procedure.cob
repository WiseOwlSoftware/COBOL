*>--- conformance-case
*> id: exit_section_from_a_sort_input_procedure
*> rules: [2002-GR-14.8.13.3-12, 2014-GR-14.9.13.3-12, GR-14.9.14.4-7]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.14.4 GR7 (§2014:14.9.13.3 GR12, §2002:14.8.13.3 GR12): EXIT SECTION passes control "to an unnamed
*> empty paragraph immediately following the last paragraph of the current section, preceding any return mechanisms
*> for that section"; the NOTE counts the return mechanisms of SORT among them. The input procedure is the paragraph
*> B, the last one of S1: "The compiler inserts a return mechanism after the last statement in the input procedure"
*> (§2023:14.9.40.4 GR11), at the end of B, ahead of the unnamed paragraph. The EXIT SECTION of the first pass
*> therefore does not end the input procedure: S2 follows, and its GO TO brings control back to B, whose end does.
*> Both released records are sorted. The output procedure is the section S3, whose return mechanism comes after its
*> unnamed paragraph, so the EXIT SECTION of its AT END phrase ends it.
*> A compiler that takes the end of B for the end of S1 sorts the record 2 alone and never shows S2.
IDENTIFICATION DIVISION.
PROGRAM-ID. EXSECSRT.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT S-FILE ASSIGN TO "exsecsrt.tmp".
DATA DIVISION.
FILE SECTION.
SD S-FILE.
01 S-REC.
   05 S-KEY PIC 9.
WORKING-STORAGE SECTION.
01 W-N PIC 9 VALUE 0.
PROCEDURE DIVISION.
S0 SECTION.
M.
    SORT S-FILE ON ASCENDING KEY S-KEY
        INPUT PROCEDURE IS B
        OUTPUT PROCEDURE IS S3
    DISPLAY "SORTED"
    STOP RUN.
S1 SECTION.
A.
    DISPLAY "A".
B.
    ADD 1 TO W-N
    IF W-N = 1
        DISPLAY "B 1"
        MOVE 2 TO S-KEY
        RELEASE S-REC
        EXIT SECTION
    END-IF
    DISPLAY "B 2"
    MOVE 1 TO S-KEY
    RELEASE S-REC.
S2 SECTION.
C.
    DISPLAY "S2"
    GO TO B.
S3 SECTION.
R1.
    RETURN S-FILE
        AT END EXIT SECTION
    END-RETURN
    IF S-KEY = 1
        DISPLAY "KEY 1"
    ELSE
        DISPLAY "KEY 2"
    END-IF
    GO TO R1.
R2.
    DISPLAY "R2".
