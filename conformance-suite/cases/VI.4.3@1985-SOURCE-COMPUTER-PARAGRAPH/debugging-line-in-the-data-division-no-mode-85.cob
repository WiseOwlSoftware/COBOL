      *>--- conformance-case
      *> id: debugging-line-in-the-data-division-no-mode-85
      *> rules: [1985-GR-VI.4.3.4-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.3.4 GR5: without the WITH DEBUGGING MODE clause
      *> "any debugging lines are compiled as if they were comment
      *> lines." The debugging line of the Data Division describes the
      *> item B, so the group G has A and C alone, and its content is
      *> AC. Fails with ABC if only the debugging lines of the
      *> Procedure Division are taken for comment lines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGDATN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A PIC X VALUE "A".
      D    05  B PIC X VALUE "B".
           05  C PIC X VALUE "C".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "[" G "]".
           STOP RUN.
