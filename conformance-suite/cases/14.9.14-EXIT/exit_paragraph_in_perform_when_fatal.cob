*>--- conformance-case
*> id: exit_paragraph_in_perform_when_fatal
*> rules: [GR-14.9.14.4-6]
*> accept: {from: 2023}
*> requires: [A.3-46]
*> source-format: free
*>---
*> §2023:14.9.14.4 GR6 with a fatal condition: the WHEN phrase leaves by EXIT PARAGRAPH, so the end of the WHEN
*> phrase (§2023:14.9.28.4 GR20, fatal: 14.6.13.1.3) is never reached and the run unit continues at P2.
IDENTIFICATION DIVISION.
PROGRAM-ID. M7.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 9.
PROCEDURE DIVISION.
P1.
    PERFORM
      ADD 1 TO N
      DISPLAY "NOT"
      WHEN EC-SIZE
        DISPLAY "W"
        EXIT PARAGRAPH
    END-PERFORM.
P2.
    DISPLAY "P2"
    STOP RUN.
