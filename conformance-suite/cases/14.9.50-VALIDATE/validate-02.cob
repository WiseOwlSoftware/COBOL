      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5577-validate-content-when-once
      *> rules: [GR-14.9.50.4-6, GR-8.4.3.2.4-1]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.50 VALIDATE (§2002:14.8.46), its content
      *> validation stage over more than one content-validation entry
      *> with a WHEN phrase. Each entry's condition-1 decides once per
      *> check whether the entry applies (§2002:13.16.61.3 GR22), and a
      *> function in it is activated when the condition is evaluated
      *> (§2023:8.4.3.2.4 GR1). TRACE displays its argument, so the
      *> output counts the activations: each WHEN's function runs ONCE
      *> per check, in entry order, whatever the shape of the check.
      *>   A  two VALID entries, both with WHEN, value in the first set
      *>   B  two INVALID entries, both with WHEN, value in neither set
      *>   C  a VALID entry with no WHEN beside one with WHEN
      *>   D  two VALID entries, both with WHEN, value in neither set:
      *>      both apply, so EC-VALIDATE-CONTENT
      *> Expected: CHECK 1 2 3 4 5 6 7, each once, and one exception,
      *> after D's two checks.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. TRACE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  TAG           PIC X.
       01  RES           PIC 9.
       PROCEDURE DIVISION USING TAG RETURNING RES.
           DISPLAY "CHECK " TAG
           MOVE 1 TO RES
           GOBACK.
       END FUNCTION TRACE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577W.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION TRACE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A         PIC X VALUE "A".
               88  VALUE "A" VALID WHEN FUNCTION TRACE("1") = 1.
               88  VALUE "Z" VALID WHEN FUNCTION TRACE("2") = 1.
           05  B         PIC X VALUE "B".
               88  VALUE "X" INVALID WHEN FUNCTION TRACE("3") = 1.
               88  VALUE "Y" INVALID WHEN FUNCTION TRACE("4") = 1.
           05  C         PIC X VALUE "C".
               88  VALUE "C" VALID.
               88  VALUE "D" VALID WHEN FUNCTION TRACE("5") = 1.
       01  G2.
           05  D         PIC X VALUE "Q".
               88  VALUE "A" VALID WHEN FUNCTION TRACE("6") = 1.
               88  VALUE "Z" VALID WHEN FUNCTION TRACE("7") = 1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-CONTENT SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-CONTENT.
       D-C.
           DISPLAY "  EC-VALIDATE-CONTENT".
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
           >>TURN EC-VALIDATE CHECKING ON
           DISPLAY "1 valid"
           VALIDATE G
           DISPLAY "2 invalid"
           VALIDATE G2
           GOBACK.
       END PROGRAM PB5577W.
      *>--- test
      *> id: pb5577-validate-destination-overlap
      *> rules: [GR-14.9.50.4-9]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.50.4 GR9 (ISO/IEC 1989:2002 §14.8.46.3 GR9): "The
      *> data item referenced by identifier-1 shall not contain or overlap
      *> any data item specified in a DESTINATION clause contained in or
      *> subordinate to the description of identifier-1." OV-A's
      *> DESTINATION names OV-B, which the operand OV-REC contains:
      *> COBOL9098 (kb/Work PB5577).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577DO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OV-REC.
          05 OV-A     PIC X DESTINATION OV-B.
          05 OV-B     PIC X.
       PROCEDURE DIVISION.
           VALIDATE OV-REC
           STOP RUN.
      *>--- test
      *> id: pb5577-validate-same-occurrence
      *> rules: [GR-14.9.50.4-9]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.50.4 GR9 (ISO/IEC 1989:2002 §14.8.46.3 GR9): "The
      *> data item referenced by identifier-1 shall not contain or overlap
      *> any data item specified in a DESTINATION clause contained in or
      *> subordinate to the description of identifier-1." A's DESTINATION
      *> names B OF ENT(2), which the operand ENT(2) contains: COBOL9098
      *> (kb/Work PB5577 review R1-2; the other occurrence is legal,
      *> pb5577-validate-other-occurrence).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577SO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ENT OCCURS 3.
             10 A       PIC 9 DESTINATION B OF ENT(2).
             10 B       PIC 9.
       PROCEDURE DIVISION.
           VALIDATE ENT(2)
           STOP RUN.
      *>--- test
      *> id: pb5577-validate-other-occurrence
      *> rules: [GR-14.9.50.4-9, GR-14.9.50.4-10]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.50.4 GR9 and GR10 (ISO/IEC 1989:2002 §14.8.46.3
      *> GR9, GR10) speak of "the data item referenced by identifier-1",
      *> the occurrence the operand's subscript names. VALIDATE ENT(2)
      *> distributes A to B OF ENT(1) and takes C's default from C OF
      *> ENT(1): neither lies in ENT(2), so the statement is legal
      *> (kb/Work PB5577 review R1-2). A DESTINATION whose subscript is a
      *> run-time quantity (Y OF E2(IX)) is not refused: it overlaps the
      *> operand only for some values, and here IX names the other one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577OO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OUT1          PIC 9 VALUE 0.
       01 TBL.
          05 ENT OCCURS 3.
             10 A       PIC 9 DESTINATION B OF ENT(1).
             10 B       PIC 9.
             10 C       PIC 9 DEFAULT C OF ENT(1) DESTINATION OUT1.
       01 IX            PIC 9 VALUE 1.
       01 T2.
          05 E2 OCCURS 2.
             10 X       PIC 9 DESTINATION Y OF E2(IX).
             10 Y       PIC 9.
       PROCEDURE DIVISION.
           MOVE "123456789" TO TBL
           VALIDATE ENT(2)
           DISPLAY TBL " " OUT1
           MOVE "78 " TO ENT(3)
           VALIDATE ENT(3)
           DISPLAY TBL " " OUT1
           MOVE "1234" TO T2
           VALIDATE E2(2)
           DISPLAY T2
           GOBACK.
       END PROGRAM PB5577OO.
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
