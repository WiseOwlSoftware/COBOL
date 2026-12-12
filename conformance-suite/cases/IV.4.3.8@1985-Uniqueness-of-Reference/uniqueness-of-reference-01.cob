      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5307-cd-name-declared-twice-1985
      *> rules: [1985-SR-IV.4.3.8.1-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5307 - §1985:IV.4.3.8.1 SR1 (cite.py --check OK): "No other
      *> name has the identical spelling and hyphenation.". A cd-name has no qualifier, so two CD
      *> entries named XCD leave `SEND XCD` (and every statement naming it)
      *> without a reference that identifies one of them. The second CD entry
      *> is refused (COBOL4250); a compiler that lets the second replace the
      *> first, so that every statement uses the last CD, fails.
      *> Fails if: the program compiles.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5307CD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG PIC X(10) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD  XCD FOR OUTPUT
           TEXT LENGTH IS OLEN
           STATUS KEY IS OST.
       CD  XCD FOR OUTPUT
           TEXT LENGTH IS PLEN
           STATUS KEY IS PST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 5 TO OLEN
           SEND XCD FROM MSG WITH EMI
           STOP RUN.
      *>--- test
      *> id: pb5307-report-name-declared-twice-1985
      *> rules: [1985-SR-IV.4.3.8.1-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5307 - §1985:IV.4.3.8.1 SR1 (cite.py --check OK): "No other
      *> name has the identical spelling and hyphenation." A report-name has
      *> no qualifier, so two RD entries named RX leave INITIATE RX and
      *> TERMINATE RX without a reference that identifies one of them. The
      *> second RD entry is refused (COBOL4250).
      *> Fails if: the program compiles.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5307RD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTF ASSIGN TO "pb5307rd.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPTF REPORT IS RX.
       REPORT SECTION.
       RD  RX PAGE LIMIT 20.
       01  DA TYPE DETAIL.
           02 LINE 1 COLUMN 1 PIC X(5) VALUE "AAAAA".
       RD  RX PAGE LIMIT 20.
       01  DB TYPE DETAIL.
           02 LINE 1 COLUMN 1 PIC X(5) VALUE "BBBBB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPTF
           INITIATE RX
           GENERATE DA
           TERMINATE RX
           CLOSE RPTF
           STOP RUN.
      *>--- test
      *> id: g85_f04_06
      *> rules: [1985-SR-IV.4.3.8.1-2]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3.8.1 SR2 - a user-defined name is uniquely referenced
      *> when "It is unique within the context of a REDEFINES clause."
      *> §1985:VI.5.10.3 SR7: "Data-name-2 must not be qualified even if it
      *> is not unique". F, FR, F1 and F2 are each declared in both G1 and
      *> G2, and each REDEFINES F names the unqualified, non-unique F: the
      *> placement makes it unique, so the program is legal. Every other
      *> reference is qualified. G1 keeps "1234", G2 "5678"; F1 OF G2 is
      *> "56", F2 OF FR OF G1 is "34"; the MOVE to F2 OF G2 goes through
      *> G2's redefinition, so F OF G2 becomes "56XY" and G1 is untouched.
      *> A compiler that refused the unqualified REDEFINES F, or bound it to
      *> G1's F, fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0406.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  F   PIC X(4) VALUE "1234".
           05  FR  REDEFINES F.
               10  F1  PIC XX.
               10  F2  PIC XX.
       01  G2.
           05  F   PIC X(4) VALUE "5678".
           05  FR  REDEFINES F.
               10  F1  PIC XX.
               10  F2  PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "A " F1 OF G2.
           DISPLAY "B " F2 OF FR OF G1.
           MOVE "XY" TO F2 OF G2.
           DISPLAY "C " F OF G2.
           DISPLAY "D " F OF G1.
           EXIT PROGRAM.
       END PROGRAM G85F0406.
      *>--- test
      *> id: 1985-SR-IV_4_3_8_1-3
      *> rules: [1985-SR-IV.4.3.8.1-3]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3.8.1 SR3 (Uniqueness of Reference). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QUALTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC-A.
           05  GRP-X.
               10  FLD    PIC X(3) VALUE "AAA".
       01  REC-B.
           05  GRP-Y.
               10  FLD    PIC X(3) VALUE "BBB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY FLD OF REC-A.
           DISPLAY FLD IN GRP-Y.
           EXIT PROGRAM.
       END PROGRAM QUALTST.
      *>--- test
      *> id: 1985-SR-IV_4_3_8_1-3-paragraph-of-other-program
      *> rules: [1985-SR-IV.4.3.8.1-3]
      *> portable: unverified
      *>---
      *> A refusal at 85. §1985:IV.4.3.8.1 SR3: "A paragraph-name or
      *> section-name appearing in a program may not be referenced
      *> from any other program" (cite.py --check OK). RR85XPI is
      *> contained in RR85XPG and PERFORMs PX, a paragraph of the
      *> containing program, so WiseOwl refuses it at 85 with
      *> COBOL1639 at that PERFORM; a compiler that accepts it
      *> fails (registrar re-read, 2026-11-15).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RR85XPG.
       PROCEDURE DIVISION.
       PO.
           CALL "RR85XPI".
           STOP RUN.
       PX.
           DISPLAY "PX".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RR85XPI.
       PROCEDURE DIVISION.
       PI.
           PERFORM PX.
           EXIT PROGRAM.
       END PROGRAM RR85XPI.
       END PROGRAM RR85XPG.
      *>--- test
      *> id: 1985-SR-IV_4_3_8_1-3-redefines-unqualified
      *> rules: [1985-SR-IV.4.3.8.1-3]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3.8.1 SR3: "uniqueness must then be established
      *> through qualification for each user-defined name explicitly
      *> referenced, except in the case of redefinition"; and
      *> §1985:VI.5.10.3 SR7: "Data-name-2 must not be qualified even
      *> if it is not unique" (both cite.py --check OK). X is
      *> declared in REC-A and in REC-B, and the REDEFINES clause of
      *> Y names X unqualified, which the exception admits: the
      *> redefined item is the entry the clause's placement names.
      *> The program must translate and run at 85; Y OF REC-A shows
      *> the two characters of REC-A's X, AB, and X OF REC-B shows
      *> CD. A compiler that refuses the unqualified REDEFINES
      *> operand fails at the translation; one that takes REC-B's X
      *> shows CD twice. The refusal half of SR3 is
      *> 1985-SR-IV_4_3_8_1-3 (registrar re-read, 2026-11-15).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RR85RDQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC-A.
           05  X  PIC X(2) VALUE "AB".
           05  Y  REDEFINES X PIC X(2).
       01  REC-B.
           05  X  PIC X(2) VALUE "CD".
       PROCEDURE DIVISION.
       P1.
           DISPLAY Y OF REC-A.
           DISPLAY X OF REC-B.
           EXIT PROGRAM.
       END PROGRAM RR85RDQ.
      *>--- test
      *> id: pb5165-key-duplicate-name-1985
      *> rules: [1985-SR-IV.4.3.8.1-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5165 - §1985:IV.4.3.8.1 SR3 (cite.py --check OK): "Identical
      *> user-defined names may appear in a source program; however, uniqueness
      *> must then be established through qualification for each user-defined
      *> name explicitly referenced, except in the case of redefinition." K, the key of the table, is declared in R1 and in R2 and written with no qualifier.
      *> Written with the qualifier the clause admits it is legal (§1985:VI.5.8.3
      *> SR2 and §1985:VI.5.11.3 SR5: "may be qualified"). From 2002 the groups
      *> above the clause's subject are implicit qualifiers (§2002:F.2, item 67;
      *> pb5165_implicit_qualifier_entry_clauses_2002).
      *> Fails if: the program compiles at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5165KY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R1.
           05  TK OCCURS 3 TIMES ASCENDING KEY IS K.
               10  K PIC 9.
       01  R2.
           05  K PIC 9.
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
      *>--- test
      *> id: pb5165-odo-duplicate-name-1985
      *> rules: [1985-SR-IV.4.3.8.1-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5165 - §1985:IV.4.3.8.1 SR3 (cite.py --check OK): "Identical
      *> user-defined names may appear in a source program; however, uniqueness
      *> must then be established through qualification for each user-defined
      *> name explicitly referenced, except in the case of redefinition." CNT, the object of DEPENDING ON, is declared in R1 and in R2 and written with no qualifier.
      *> Written with the qualifier the clause admits it is legal (§1985:VI.5.8.3
      *> SR2 and §1985:VI.5.11.3 SR5: "may be qualified"). From 2002 the groups
      *> above the clause's subject are implicit qualifiers (§2002:F.2, item 67;
      *> pb5165_implicit_qualifier_entry_clauses_2002).
      *> Fails if: the program compiles at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5165OD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R1.
           05  CNT PIC 9 VALUE 2.
           05  T PIC X OCCURS 1 TO 5 TIMES DEPENDING ON CNT.
       01  R2.
           05  CNT PIC 9 VALUE 4.
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
      *>--- test
      *> id: pb5165-renames-duplicate-name-1985
      *> rules: [1985-SR-IV.4.3.8.1-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5165 - §1985:IV.4.3.8.1 SR3 (cite.py --check OK): "Identical
      *> user-defined names may appear in a source program; however, uniqueness
      *> must then be established through qualification for each user-defined
      *> name explicitly referenced, except in the case of redefinition." X and Y, the operands of RENAMES, are each declared in R1 and in R2 and written with no qualifier.
      *> Written with the qualifier the clause admits it is legal (§1985:VI.5.8.3
      *> SR2 and §1985:VI.5.11.3 SR5: "may be qualified"). From 2002 the groups
      *> above the clause's subject are implicit qualifiers (§2002:F.2, item 67;
      *> pb5165_implicit_qualifier_entry_clauses_2002).
      *> Fails if: the program compiles at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5165RN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R1.
           05  X PIC X.
           05  Y PIC X.
       66  XY RENAMES X THRU Y.
       01  R2.
           05  X PIC X.
           05  Y PIC X.
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
      *>--- test
      *> id: pb5627-ambiguous-record-key-85
      *> rules: [1985-SR-IV.4.3.8.1-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5627. §1985:IV.4.3.8.1 SR3 (cite.py: OK): "uniqueness
      *> must then be established through qualification for each
      *> user-defined name explicitly referenced". RECORD KEY IS K names a
      *> K in the file's record and a K in Working-Storage, and nothing
      *> qualifies it. The refusal (COBOL1639) names that rule at
      *> COBOL-85, not §2023:8.4.2.2.3 SR1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5627E.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb5627e.txt"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC.
           05  K PIC X(4).
           05  F-DATA PIC X(4).
       WORKING-STORAGE SECTION.
       01  W-G.
           05  K PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
      *>--- test
      *> id: pb5978-file-name-as-data-cites-1985-85
      *> rules: [1985-SR-IV.4.3.8.1-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5978. A refusal at 85. §1985:IV.4.3.8 (cite.py:
      *> OK): "a statement in a COBOL program must contain a reference
      *> which uniquely identifies that resource". FX is a file-name
      *> (§1985:VII.2.3, the file control entry), so MOVE FX TO Y
      *> names no data item and is refused (COBOL1639). The refusal
      *> says what FX is declared as and cites the clause of the
      *> edition the program is compiled at: §1985:VII.2.3, never the
      *> COBOL-2023 file control clause. A compiler that accepts the
      *> MOVE, or a refusal citing another edition's clause, fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5978F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FX ASSIGN TO "p5978f.dat".
       DATA DIVISION.
       FILE SECTION.
       FD FX.
       01 FX-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 Y PIC X(10).
       PROCEDURE DIVISION.
       P-1.
           MOVE FX TO Y
           STOP RUN.
      *>--- test
      *> id: pb6488-s2-proc-other-program-2002
      *> rules: [1985-SR-IV.4.3.8.1-3]
      *> portable: unverified
      *>---
      *> PB6488 S2: the 2002 counterpart of 1985-SR-IV_4_3_8_1-3-paragraph-of-other-program, the same program. At --std 2002 the message cites this
      *> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
      *> A refusal at 85. §1985:IV.4.3.8.1 SR3: "A paragraph-name or
      *> section-name appearing in a program may not be referenced
      *> from any other program" (cite.py --check OK). RR85XPI is
      *> contained in P6488S2PROCOTHERPROGRAM2002 and PERFORMs PX, a paragraph of the
      *> containing program, so WiseOwl refuses it at 85 with
      *> COBOL1639 at that PERFORM; a compiler that accepts it
      *> fails (registrar re-read, 2026-11-15).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S2PROCOTHERPROGRAM2002.
       PROCEDURE DIVISION.
       PO.
           CALL "RR85XPI".
           STOP RUN.
       PX.
           DISPLAY "PX".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RR85XPI.
       PROCEDURE DIVISION.
       PI.
           PERFORM PX.
           EXIT PROGRAM.
       END PROGRAM RR85XPI.
       END PROGRAM P6488S2PROCOTHERPROGRAM2002.
