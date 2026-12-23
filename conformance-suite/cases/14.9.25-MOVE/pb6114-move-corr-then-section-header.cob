*>--- conformance-case
*> id: pb6114-move-corr-then-section-header
*> rules: [FMT-14.9.25.2, 1985-FMT-VI.6.19.2, SR-14.5.1-p6]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB6114. MOVE CORRESPONDING Format 2 prints exactly one receiving identifier, but the word after the completed
*> statement here begins a SECTION header, so the statement is whole and the separator period before the header is missing.
*> WHAT THIS PINS: the refusal is COBOL0307 (a period may be missing), not COBOL2269 'is not a second receiver'. The case
*> fails if the header is read as a receiver again.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6114M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05 F1 PIC 9(3).
       01  G2.
           05 F1 PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-P SECTION.
           MOVE CORR G1 TO G2
       S2 SECTION.
           STOP RUN.
