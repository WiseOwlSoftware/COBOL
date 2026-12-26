*>--- conformance-case
*> id: exit_section_from_a_range_that_ends_with_the_section
*> rules: [2002-GR-14.8.13.3-12, 2014-GR-14.9.13.3-12, GR-14.9.14.4-7]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.14.4 GR7 (§2014:14.9.13.3 GR12, §2002:14.8.13.3 GR12): EXIT SECTION passes control "to an unnamed
*> empty paragraph immediately following the last paragraph of the current section, preceding any return mechanisms
*> for that section". PERFORM A THRU S1 names the section as procedure-name-2, so its return mechanism is one of the
*> section (§2023:14.9.28.4 GR5 b), after the unnamed paragraph. EXIT SECTION in A, the first paragraph, skips B and
*> returns; EXIT SECTION in B, the last paragraph, returns too, and S2 never runs.
IDENTIFICATION DIVISION.
PROGRAM-ID. EXSECEND.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-N PIC 9 VALUE 0.
PROCEDURE DIVISION.
S0 SECTION.
M.
    PERFORM A THRU S1
    DISPLAY "RETURNED 1"
    PERFORM A THRU S1
    DISPLAY "RETURNED 2"
    STOP RUN.
S1 SECTION.
A.
    ADD 1 TO W-N
    DISPLAY "A"
    IF W-N = 1
        EXIT SECTION
    END-IF.
B.
    DISPLAY "B"
    EXIT SECTION.
S2 SECTION.
C.
    DISPLAY "S2"
    STOP RUN.
