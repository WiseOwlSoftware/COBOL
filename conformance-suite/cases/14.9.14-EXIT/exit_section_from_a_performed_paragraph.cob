*>--- conformance-case
*> id: exit_section_from_a_performed_paragraph
*> rules: [2002-GR-14.8.13.3-12, 2014-GR-14.9.13.3-12, GR-14.9.14.4-7]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.14.4 GR7 (§2014:14.9.13.3 GR12, §2002:14.8.13.3 GR12): EXIT SECTION passes control "to an unnamed
*> empty paragraph immediately following the last paragraph of the current section, preceding any return mechanisms
*> for that section". B is the last paragraph of S1 and is performed by itself: the return of that PERFORM
*> statement is at the end of B, ahead of the unnamed paragraph (§2023:14.9.28.4 GR5 a), so control does not pass
*> it and goes on to S2. A compiler that takes the end of the last paragraph for the end of the section shows
*> RETURNED.
IDENTIFICATION DIVISION.
PROGRAM-ID. EXSECPAR.
PROCEDURE DIVISION.
S1 SECTION.
A.
    PERFORM B
    DISPLAY "RETURNED"
    STOP RUN.
B.
    DISPLAY "B"
    EXIT SECTION.
S2 SECTION.
C.
    DISPLAY "S2"
    STOP RUN.
