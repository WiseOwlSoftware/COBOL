      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb3568-validate-ref-modified-operand
      *> rules: [SR-14.9.50.3-1]
      *> portable: unverified
      *>---
      *> A reference-modified identifier-1: VALIDATE WS-A (1:2). Expected: COBOL4777.
      *> ISO §2023:14.9.50.3 SR1 - "Identifier-1 shall reference a data item described in the file, linkage,
      *> local-storage, or working-storage section. Identifier-1 shall not be reference-modified."
      *>   cite.py: OK  §2023:14.9.50.3 SR1  (Syntax rules)
      *> The VALIDATE statement is implemented (kb/Work PB5577) and its syntax rules are the statement's own: the operand of
      *> the statement is an identifier (kb/Work PB3568). The statement is the only violation; the program is
      *> otherwise legal. VALIDATE exists from COBOL-2002; at --std 85 it is a user word, so no 85 refusal is named.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3568B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE WS-A (1:2).
           STOP RUN.
      *>--- test
      *> id: pb3568-validate-report-item-operand
      *> rules: [SR-14.9.50.3-1]
      *> portable: unverified
      *>---
      *> An identifier-1 described in the REPORT SECTION (a sum counter, SUM W), not in one of the four sections the
      *> rule lists. Expected: COBOL4777.
      *> ISO §2023:14.9.50.3 SR1 - "Identifier-1 shall reference a data item described in the file, linkage,
      *> local-storage, or working-storage section. Identifier-1 shall not be reference-modified."
      *>   cite.py: OK  §2023:14.9.50.3 SR1  (Syntax rules)
      *> The VALIDATE statement is implemented (kb/Work PB5577) and its syntax rules are the statement's own: the operand of
      *> the statement is an identifier (kb/Work PB3568). The statement is the only violation; the program is
      *> otherwise legal. VALIDATE exists from COBOL-2002; at --std 85 it is a user word, so no 85 refusal is named.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3568C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb3568c.dat"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD PRT REPORT IS RP.
       WORKING-STORAGE SECTION.
       01 W PIC 9.
       REPORT SECTION.
       RD RP PAGE LIMIT 10 LINES.
       01 DET TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC 9 SOURCE W.
          05 RGI COLUMN 5 PIC 9 SUM W.
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE RGI.
           STOP RUN.
      *>--- test
      *> id: pb3568-validate-undefined-operand
      *> rules: [SR-14.9.50.3-1]
      *> portable: unverified
      *>---
      *> An operand that names nothing is not a data item described in any section: VALIDATE WS-A NOSUCH-ITEM.
      *> SETTING (fuzz fz02791, `VALIDATE WS-ALPHA SETTING WS-STATUS`) is no word of the statement, so it is a
      *> third operand and undefined. Expected: COBOL1639 for the undefined name (the one every identifier gets).
      *> ISO §2023:14.9.50.3 SR1 - "Identifier-1 shall reference a data item described in the file, linkage,
      *> local-storage, or working-storage section. Identifier-1 shall not be reference-modified."
      *>   cite.py: OK  §2023:14.9.50.3 SR1  (Syntax rules)
      *> The VALIDATE statement is implemented (kb/Work PB5577) and its syntax rules are the statement's own: the operand of
      *> the statement is an identifier (kb/Work PB3568). The statement is the only violation; the program is
      *> otherwise legal. VALIDATE exists from COBOL-2002; at --std 85 it is a user word, so no 85 refusal is named.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3568A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE WS-A NOSUCH-ITEM.
           STOP RUN.
      *>--- test
      *> id: pb4948-validate-qualified-ref-modified-operand
      *> rules: [SR-14.9.50.3-1]
      *> portable: unverified
      *>---
      *> A reference-modified identifier-1 written with a qualifier: VALIDATE WS-A OF WS-G (1:2). Expected: COBOL4777.
      *> ISO §2023:14.9.50.3 SR1 - "Identifier-1 shall not be reference-modified." The qualification absorbs the
      *> reference modifier in the parse tree (qualification : (OF | IN) cobolWord (subscriptPart | refModPart)*),
      *> so the screen must read both spellings (kb/Work PB4948); the unqualified spelling is
      *> pb3568-validate-ref-modified-operand. The statement is the only violation; the program is otherwise legal.
      *> VALIDATE exists from COBOL-2002; at --std 85 it is a user word, so no 85 refusal is named.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4948A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-G.
          05 WS-A PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE WS-A OF WS-G (1:2).
           STOP RUN.
      *>--- test
      *> id: pb6395-validate-special-register-operand
      *> rules: [SR-14.9.50.3-1]
      *> portable: unverified
      *>---
      *> A special register as the second identifier-1 of a VALIDATE: VALIDATE WS-A LINAGE-COUNTER. Expected: COBOL4777.
      *> ISO §2023:14.9.50.3 SR1 - "Identifier-1 shall reference a data item described in the file, linkage,
      *> local-storage, or working-storage section."
      *>   cite.py: OK  §2023:14.9.50.3 SR1  (Syntax rules)
      *> LINAGE-COUNTER is "generated by the presence of a LINAGE clause" (§2023:8.4.3.14.1), described in no section. The resolver defers it in an
      *> operand position that does not read it, and the VALIDATE binder used to drop the deferred operand from the series
      *> of implicit VALIDATE statements (§2023:14.9.50.4 GR3): the program compiled with a warning that the statement
      *> aborts the run unit, then ran, validated WS-A and skipped the register (kb/Work PB6395). The statement is the
      *> only violation; the program is otherwise legal. VALIDATE exists from COBOL-2002; at --std 85 it is a user word,
      *> so no 85 refusal is named.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6395V.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LIN-FILE ASSIGN TO "pb6395.txt"
               ORGANIZATION SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD LIN-FILE LINAGE IS 10 LINES.
       01 LIN-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(2) VALUE 12.
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE WS-A LINAGE-COUNTER.
           STOP RUN.
      *>--- test
      *> id: pb3568-validate-index-operand
      *> rules: [SR-14.9.50.3-2]
      *> portable: unverified
      *>---
      *> A data item of class index (USAGE INDEX): VALIDATE WS-I. Expected: COBOL4778.
      *> ISO §2023:14.9.50.3 SR2 - "Identifier-1 shall not reference a data item of class index, message-tag,
      *> object, or pointer."
      *>   cite.py: OK  §2023:14.9.50.3 SR2  (Syntax rules)
      *> The VALIDATE statement is implemented (kb/Work PB5577) and its syntax rules are the statement's own: the operand of
      *> the statement is an identifier (kb/Work PB3568). The statement is the only violation; the program is
      *> otherwise legal. VALIDATE exists from COBOL-2002; at --std 85 it is a user word, so no 85 refusal is named.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3568E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-I USAGE INDEX.
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE WS-I.
           STOP RUN.
      *>--- test
      *> id: pb3568-validate-object-operand
      *> rules: [SR-14.9.50.3-2]
      *> portable: unverified
      *>---
      *> A data item of class object (USAGE OBJECT REFERENCE): VALIDATE WS-O. Expected: COBOL4778.
      *> ISO §2023:14.9.50.3 SR2 - "Identifier-1 shall not reference a data item of class index, message-tag,
      *> object, or pointer."
      *>   cite.py: OK  §2023:14.9.50.3 SR2  (Syntax rules)
      *> The VALIDATE statement is implemented (kb/Work PB5577) and its syntax rules are the statement's own: the operand of
      *> the statement is an identifier (kb/Work PB3568). The statement is the only violation; the program is
      *> otherwise legal. VALIDATE exists from COBOL-2002; at --std 85 it is a user word, so no 85 refusal is named.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3568F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-O USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE WS-O.
           STOP RUN.
      *>--- test
      *> id: pb3568-validate-pointer-operand
      *> rules: [SR-14.9.50.3-2]
      *> portable: unverified
      *>---
      *> A data item of class pointer (USAGE POINTER): VALIDATE WS-P. Expected: COBOL4778.
      *> ISO §2023:14.9.50.3 SR2 - "Identifier-1 shall not reference a data item of class index, message-tag,
      *> object, or pointer."
      *>   cite.py: OK  §2023:14.9.50.3 SR2  (Syntax rules)
      *> The VALIDATE statement is implemented (kb/Work PB5577) and its syntax rules are the statement's own: the operand of
      *> the statement is an identifier (kb/Work PB3568). The statement is the only violation; the program is
      *> otherwise legal. VALIDATE exists from COBOL-2002; at --std 85 it is a user word, so no 85 refusal is named.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3568D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE WS-P.
           STOP RUN.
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
