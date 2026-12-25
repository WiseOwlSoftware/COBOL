*>--- conformance-case
*> id: a42-screen-section-at-85
*> rules: []
*> source-format: free
*> portable: unverified
*>---
      *> The SCREEN SECTION at --std 85. ANSI X3.23-1985 has no screen section (§1985:VI.4.5.2 lists
      *> the sections of its Data Division); the section begins with COBOL-2002 (§2002:13.8), so the
      *> program is refused by the introduction gate of the section, COBOL0900, which names it.
      *> Fails if the section compiles at 85 or draws a syntax error in place of the named refusal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A42S85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X VALUE "A".
       SCREEN SECTION.
       01 SG.
          05 SI1 PIC X FROM WS-X.
       PROCEDURE DIVISION.
           STOP RUN.
