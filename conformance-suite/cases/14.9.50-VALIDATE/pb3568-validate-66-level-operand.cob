      *>--- conformance-case
      *> id: pb3568-validate-66-level-operand
      *> rules: [SR-14.9.50.3-4, 2014-SR-14.9.46.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> A 66-level entry (RENAMES): VALIDATE R. Expected: COBOL4779.
      *> ISO §2023:14.9.50.3 SR4 - "Identifier-1 shall not reference a 66-level entry."
      *>   cite.py: OK  §2023:14.9.50.3 SR4  (Syntax rules)
      *> The VALIDATE statement is implemented (kb/Work PB5577) and its syntax rules are the statement's own: the operand of
      *> the statement is an identifier (kb/Work PB3568). The statement is the only violation; the program is
      *> otherwise legal. VALIDATE exists from COBOL-2002; at --std 85 it is a user word, so no 85 refusal is named.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3568G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 G1 PIC X(3).
       66 R RENAMES G1.
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE R.
           STOP RUN.
