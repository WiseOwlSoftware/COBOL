      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb3568-validate-66-level-operand
      *> rules: [SR-14.9.50.3-4]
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
      *>--- test
      *> id: pb3568-validate-any-length-operand
      *> rules: [SR-14.9.50.3-5]
      *> portable: unverified
      *>---
      *> An item described with the ANY LENGTH clause (a linkage item of a CONTAINED program, where §2023:13.18.2.3 SR2
      *> admits the clause): VALIDATE K. Expected: COBOL4779.
      *> ISO §2023:14.9.50.3 SR5 - "Identifier-1 shall not be described with the ANY LENGTH clause."
      *>   cite.py: OK  §2023:14.9.50.3 SR5  (Syntax rules)
      *> The VALIDATE statement is implemented (kb/Work PB5577) and its syntax rules are the statement's own: the operand of
      *> the statement is an identifier (kb/Work PB3568). The statement is the only violation; the program is
      *> otherwise legal. VALIDATE exists from COBOL-2002; at --std 85 it is a user word, so no 85 refusal is named.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3568H.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "PB3568HI" USING "A".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3568HI.
       DATA DIVISION.
       LINKAGE SECTION.
       01 K PIC X ANY LENGTH.
       PROCEDURE DIVISION USING K.
       INNER-P.
           VALIDATE K.
           GOBACK.
       END PROGRAM PB3568HI.
       END PROGRAM PB3568H.
      *>--- test
      *> id: pb1154-validate-multi-in-f3
      *> rules: [SR-14.9.50.3-6]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.50.3 SR6 — "A VALIDATE statement that specifies more than one
      *> identifier shall not be specified in an exception-checking PERFORM
      *> statement." VALIDATE N M names two identifiers.
      *>   cite.py: OK  §2023:14.9.50.3 SR6  (Syntax rules)
      *> The statement is the only violation; the program is otherwise legal.
      *> Expected: COBOL1607, positioned at the offending statement (kb/Work PB1154).
      *> ONLY 2023 is named: the exception-checking PERFORM is new in
      *> COBOL-2023 (Annex E.3.3 item 36).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1154D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 M PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               VALIDATE N M
           WHEN EC-SIZE
               DISPLAY "A"
           END-PERFORM.
           STOP RUN.
