      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1989-AR-A_2_31_3-1
      *> rules: [1989-AR-A.2.31.3-1]
      *> portable: unverified
      *>---
      *> §1989:A.2.31.3 AR1 (THE ORD FUNCTION). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1627 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(3).
       PROCEDURE DIVISION.
       P1.
           COMPUTE N = FUNCTION ORD("AB").
           DISPLAY N.
           STOP RUN.
      *>--- test
      *> id: pb5162_ord_numeric_edited_85
      *> rules: [1989-AR-A.2.31.3-1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION ORD) and fixes none: without a
      *> PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION ORD returns "the
      *> ordinal position of argument-1 in the collating sequence for
      *> the program" (§1989:A.2.31.4 RV1). No portable program
      *> observes the expected lines, so the test stays out of the
      *> portable suite and WiseOwl alone runs it.
      *> kb/Work PB5162 - the 1989 ORD function asks for CLASS
      *> alphanumeric, which holds the numeric edited category.
      *>
      *> §1989:A.2.31.3 AR1 (cite.py --check): "Argument-1 must be
      *> one character in length and must be class alphabetic or
      *> alphanumeric"; §1985:IV.4.3.3: "The alphanumeric class
      *> includes the categories of alphanumeric edited, numeric
      *> edited, and alphanumeric (without editing)". A one-position
      *> PIC Z or PIC * item is numeric edited, so class
      *> alphanumeric, and is an ORD argument; §1989:A.2.31.4: the
      *> value is its ordinal position in the program collating
      *> sequence, here the native one (the code of the character
      *> plus 1, as ORD ("A") is 66). Z1 holds "7" (56), Z2 the
      *> check-protect "*" of a zero (43) and Z3 the space a
      *> zero-suppressed zero leaves (33). The program fails to
      *> compile if the 2002 CATEGORY rule (§2023:15.70.3 AR1;
      *> pb658-ord-numeric-edited-argument) is applied at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5162A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N  PIC 9(3).
       01 Z1 PIC Z.
       01 Z2 PIC *.
       01 Z3 PIC Z.
       01  N-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 7 TO Z1.
           MOVE 0 TO Z2.
           MOVE 0 TO Z3.
           COMPUTE N = FUNCTION ORD (Z1).
           MOVE N TO N-E
           DISPLAY N-E.
           COMPUTE N = FUNCTION ORD (Z2).
           MOVE N TO N-E
           DISPLAY N-E.
           COMPUTE N = FUNCTION ORD (Z3).
           MOVE N TO N-E
           DISPLAY N-E.
           EXIT PROGRAM.
       END PROGRAM PB5162A.
      *>--- test
      *> id: g85_bf03_08
      *> rules: [1989-FMT-A.2.31.2, 1989-RV-A.2.31.4-1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION ORD) and fixes none: without a
      *> PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION ORD returns "the
      *> ordinal position of argument-1 in the collating sequence for
      *> the program" (§1989:A.2.31.4 RV1). No portable program
      *> observes the expected lines, so the test stays out of the
      *> portable suite and WiseOwl alone runs it.
      *> §1989:A.2.31.2 - the format FUNCTION ORD ( argument-1 ), with a
      *> literal, an alphanumeric and an alphabetic argument
      *> (§1989:A.2.31.3 AR1). §1989:A.2.31.4 RV1 - the returned value
      *> is the ordinal position of argument-1 in the collating sequence
      *> for the program. AL puts "C" "B" "A" at positions 1 2 3; the
      *> other native characters follow in native order (§1985:VI.4.5.4
      *> GR4), so "D" is position 3 + 65 + 1 = 69 (65 native
      *> characters precede "A"). An ORD that used the native order
      *> prints 68 67 66 69 instead.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0308.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL
           PROGRAM COLLATING SEQUENCE IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS "C" "B" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  XB PIC X VALUE "B".
       01  AA PIC A VALUE "A".
       01  XD PIC X VALUE "D".
       01  N5 PIC 9(5).
       01  N5-E PIC ZZZZ9.
       PROCEDURE DIVISION.
       P1.
           COMPUTE N5 = FUNCTION ORD ( "C" ).
           MOVE N5 TO N5-E
           DISPLAY "ORD-C=" N5-E.
           COMPUTE N5 = FUNCTION ORD(XB).
           MOVE N5 TO N5-E
           DISPLAY "ORD-B=" N5-E.
           COMPUTE N5 = FUNCTION ORD(AA).
           MOVE N5 TO N5-E
           DISPLAY "ORD-A=" N5-E.
           COMPUTE N5 = FUNCTION ORD(XD).
           MOVE N5 TO N5-E
           DISPLAY "ORD-D=" N5-E.
           EXIT PROGRAM.
       END PROGRAM G85BF0308.
      *>--- test
      *> id: 1989-GR-A_2_31_1-p1
      *> rules: [1989-GR-A.2.31.1-p1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION ORD) and fixes none: without a
      *> PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION ORD returns "the
      *> ordinal position of argument-1 in the collating sequence for
      *> the program" (§1989:A.2.31.4 RV1). No portable program
      *> observes the expected lines, so the test stays out of the
      *> portable suite and WiseOwl alone runs it.
      *> §1989:A.2.31.1 p1 (THE ORD FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Its
      *> expected outcome rests on the implementor's determination
      *> DOC-A.1-8 (the ordinal position of a native character is its
      *> code unit plus one), not on the rule alone. Placed from written
      *> and run by the PB5453 reader of lineage-reads-1985/s-21.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S21ORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(6)V9(6) VALUE 0.
       01 W PIC S9(6)V9(6) VALUE 0.
       01 X PIC X(30) VALUE SPACES.
       01 A1 PIC A(3) VALUE "DOG".
       01 A2 PIC A(3) VALUE "CAT".
       01 C1 PIC X VALUE LOW-VALUE.
       01 E PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       P-1.
           COMPUTE R = FUNCTION ORD(C1).
           IF NOT (R = 1)
               DISPLAY "BAD ORD1" MOVE 1 TO E.
           MOVE FUNCTION CHAR(FUNCTION ORD("Q")) TO X.
           IF NOT (X = "Q")
               DISPLAY "BAD ORD2" MOVE 1 TO E.
           COMPUTE R = FUNCTION ORD("B") - FUNCTION ORD("A").
           IF NOT (R = 1)
               DISPLAY "BAD ORD3" MOVE 1 TO E.
           COMPUTE W = FUNCTION MOD(FUNCTION ORD(C1) 5).
           IF NOT (W = 1)
               DISPLAY "BAD ORD4" MOVE 1 TO E.
           IF E = 0 DISPLAY "S21ORD OK" ELSE DISPLAY "S21ORD FAIL".
           EXIT PROGRAM.
       END PROGRAM S21ORD.
