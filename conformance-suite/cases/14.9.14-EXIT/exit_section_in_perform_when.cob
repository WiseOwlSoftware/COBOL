*>--- conformance-case
*> id: exit_section_in_perform_when
*> rules: [GR-14.9.14.4-7]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:14.9.14.4 GR7: EXIT SECTION in a WHEN phrase passes control to the end of the section, where the
*> return of PERFORM S3 stands: P2 follows W, and P4 does not run.
IDENTIFICATION DIVISION.
PROGRAM-ID. M4.
PROCEDURE DIVISION.
S1 SECTION.
P1.
    PERFORM S3 DISPLAY "P2"
    STOP RUN.
S3 SECTION.
P3.
    PERFORM
      RAISE EXCEPTION EC-STORAGE-NOT-ALLOC
      DISPLAY "NOT"
      WHEN EC-STORAGE
        DISPLAY "W"
        EXIT SECTION
    END-PERFORM
    DISPLAY "NO".
P4. DISPLAY "NO4".
