*>--- conformance-case
*> id: exit_section_from_a_performed_thru_range
*> rules: [2002-GR-14.8.13.3-12, 2014-GR-14.9.13.3-12, GR-14.9.14.4-7]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.14.4 GR7 (§2014:14.9.13.3 GR12, §2002:14.8.13.3 GR12): EXIT SECTION passes control "to an unnamed
*> empty paragraph immediately following the last paragraph of the current section, preceding any return mechanisms
*> for that section". PERFORM A THRU B names B, the last paragraph of S1, as procedure-name-2: "the return
*> mechanism is after the last statement of procedure-name-2" (§2023:14.9.28.4 GR5 b), so it is at the end of B,
*> ahead of the unnamed paragraph. The first PERFORM leaves B at its end and returns; in the second one B executes
*> EXIT SECTION, control does not pass the return mechanism, and S2 follows.
IDENTIFICATION DIVISION.
PROGRAM-ID. EXSECTHR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-N PIC 9 VALUE 0.
PROCEDURE DIVISION.
S0 SECTION.
M.
    PERFORM A THRU B
    DISPLAY "RETURNED 1"
    PERFORM A THRU B
    DISPLAY "RETURNED 2"
    STOP RUN.
S1 SECTION.
A.
    ADD 1 TO W-N
    DISPLAY "A".
B.
    DISPLAY "B"
    IF W-N = 2
        EXIT SECTION
    END-IF
    DISPLAY "END OF B".
S2 SECTION.
C.
    DISPLAY "S2"
    STOP RUN.
