*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb4795-max-identity-sum-non-integral
*> rules: [AR-15.3-6]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB4795 refused S2 + FUNCTION MAX (S2).
      *>
      *> kb/Work PB5889 (the ruling of 2026-11-21): the integer-
      *> argument screen refuses an argument only when it can name a
      *> value of the operands at which the expression is not an
      *> integer, and accepts the rest with a run-time check of the
      *> value. §2023:15.3 AR6 (cite.py --check): "An arithmetic
      *> expression that will always result in an integer value or an
      *> integer data item shall be specified"; §1989:A.2.2 AR4
      *> (cite.py --check) the same at COBOL-85.
      *>
      *> A one-argument MAX returns its argument (§2023:15.59.4), so
      *> the argument is 0.4 at S2 = 0.2; the screen names no
      *> counterexample and the value is checked at run time.
      *>
      *> From COBOL-2002 a value that is not an integer is an
      *> incorrect argument: §2023:15.3 AR14 (cite.py --check) "the
      *> EC-ARGUMENT-FUNCTION exception condition is set to exist".
      *> Checking is turned on, so the declarative shows RAISED and
      *> RESUME continues with the next statement (EXPECTED: RAISED,
      *> DONE). At COBOL-85 the same run terminates
      *> (pb5889_run_time_check_85).
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB4795MAX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S2   PIC 9V9 VALUE 0.2.
       01 T    PIC 9(9).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "RAISED".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           COMPUTE T = FUNCTION FACTORIAL (S2 + FUNCTION MAX (S2))
           DISPLAY "DONE".
           GOBACK.
END PROGRAM NEGPB4795MAX.
*>--- test
*> id: pb4796-abs-signed-difference-non-integral
*> rules: [AR-15.3-6]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB4796 refused G2 - FUNCTION ABS (G2) over a signed
      *> G2.
      *>
      *> kb/Work PB5889 (the ruling of 2026-11-21): the integer-
      *> argument screen refuses an argument only when it can name a
      *> value of the operands at which the expression is not an
      *> integer, and accepts the rest with a run-time check of the
      *> value. §2023:15.3 AR6 (cite.py --check): "An arithmetic
      *> expression that will always result in an integer value or an
      *> integer data item shall be specified"; §1989:A.2.2 AR4
      *> (cite.py --check) the same at COBOL-85.
      *>
      *> G2 - ABS (G2) is 0 where G2 is not negative and 2 * G2 where
      *> it is (§2023:15.7.4): -0.4 at G2 = -0.2, the value given
      *> here; the screen names no counterexample and the value is
      *> checked at run time.
      *>
      *> From COBOL-2002 a value that is not an integer is an
      *> incorrect argument: §2023:15.3 AR14 (cite.py --check) "the
      *> EC-ARGUMENT-FUNCTION exception condition is set to exist".
      *> Checking is turned on, so the declarative shows RAISED and
      *> RESUME continues with the next statement (EXPECTED: RAISED,
      *> DONE). At COBOL-85 the same run terminates
      *> (pb5889_run_time_check_85).
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB4796SGNDIFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G2   PIC S9V9 VALUE -0.2.
       01 T    PIC 9(9).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "RAISED".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           COMPUTE T = FUNCTION FACTORIAL (G2 - FUNCTION ABS (G2))
           DISPLAY "DONE".
           GOBACK.
END PROGRAM NEGPB4796SGNDIFF.
*>--- test
*> id: pb58-char-fraction
*> rules: [AR-15.3-6]
*> portable: unverified
*>---
      *> PB58 - the argument-screen predicate the class column could not carry. ISO 15.15.3 r1: "Argument-1 shall be an integer" (15.3 type 6) - a PIC 9(3)V99 item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGCHARFRACTION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X3    PIC X(3) VALUE "ABC".
       01 X1    PIC X VALUE "A".
       01 N9    PIC 9(3) VALUE 5.
       01 N9V   PIC 9(3)V99 VALUE 5.5.
       01 S9    PIC S9(3) VALUE 5.
       01 C9    PIC 9(3) COMP VALUE 5.
       01 NAT   PIC N(2) VALUE N"AB".
       01 R     PIC S9(9)V99.
       01 T     PIC 9(4).
       01 A20   PIC X(20).
       01 TDEF  TYPEDEF STRONG.
          05 TF PIC X(2).
       01 SG    TYPE TDEF.
       PROCEDURE DIVISION.
           MOVE FUNCTION CHAR(N9V) TO A20.
           STOP RUN.
*>--- test
*> id: pb58-dateofint-frac
*> rules: [AR-15.3-6]
*> portable: unverified
*>---
      *> PB58 - the argument-screen predicate the class column could not carry. ISO 15.22.3 r1: integer date form is 15.3 type 6 - a scaled item is not an integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGDATEOFINTFRAC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X3    PIC X(3) VALUE "ABC".
       01 X1    PIC X VALUE "A".
       01 N9    PIC 9(3) VALUE 5.
       01 N9V   PIC 9(3)V99 VALUE 5.5.
       01 S9    PIC S9(3) VALUE 5.
       01 C9    PIC 9(3) COMP VALUE 5.
       01 NAT   PIC N(2) VALUE N"AB".
       01 R     PIC S9(9)V99.
       01 T     PIC 9(4).
       01 A20   PIC X(20).
       01 TDEF  TYPEDEF STRONG.
          05 TF PIC X(2).
       01 SG    TYPE TDEF.
       PROCEDURE DIVISION.
           COMPUTE T = FUNCTION DATE-OF-INTEGER(N9V).
           STOP RUN.
*>--- test
*> id: pb617-integer-expr-literal-sum
*> rules: [AR-15.3-6]
*> portable: unverified
*>---
*> kb/Work PB617 - a LITERAL-ONLY arithmetic expression at an integer argument position. 15.3 type 6:
*> "An arithmetic expression that will always result in an integer value or an integer data item shall be
*> specified" (cite.py: OK 15.3 6)); 15.15.3 r1: "Argument-1 shall be an integer" (cite.py: OK
*> 15.15.3 1)). 1.5 + 1 is an arithmetic expression (8.8.1.1) whose value is 2.5 for every execution, so
*> it never results in an integer. Before the fix the always-integral screen's additive walk accumulated
*> DATA ITEMS only; a literal's fraction never entered it, so this compiled clean while the bare
*> CHAR(1.5) was refused (COBOL1627). The admitted twin is conformance:wiseowl/cases/15.3-Arguments/pb617_integer_arg_literal_constant.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB617LITSUM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R PIC 9(3).
PROCEDURE DIVISION.
MAIN.
    COMPUTE R = FUNCTION ORD(FUNCTION CHAR(1.5 + 1)).
    STOP RUN.
*>--- test
*> id: pb4709_integer_row_argument_order
*> rules: [AR-15.3-6, GR-8.4.3.2.4-2]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> PB4709 review round 2 (R2-1) - an Integer-row argument written with fraction digits (WS-B * 2.0) reaches the function in its
      *> scale-0 form (ISO 15.2 item 5, 15.3 item 6) and is STILL evaluated in its place in the argument list: ISO 8.4.3.2.4 GR2, "At
      *> the time reference is made to a function, its arguments are evaluated individually in the order specified in the list of
      *> arguments, from left to right" (cite.py --check 8.4.3.2.4 OK). RVBMP adds 1 to the EXTERNAL WS-B and answers twice its formal
      *> (the same storage), so with WS-B = 2 the earlier argument is read BEFORE the activation of RVBMP in the later one:
      *>   SUM(WS-B * 2.0, RVBMP(WS-B))      = 4 + 6 = 10      SUM(WS-B + 1.0, RVBMP(WS-B))     = 3 + 6 = 9
      *>   MAX(WS-B * 2.0, RVBMP(WS-B) - 3)  = MAX(4, 3) = 4   SUM(ABS(WS-B + 1.0), RVBMP(WS-B)) = 3 + 6 = 9
      *> and WS-B is 3 afterwards in every line.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. RVBMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-B PIC 9(15) EXTERNAL.
       LINKAGE SECTION.
       01 L-X PIC 9(15).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       P.
           ADD 1 TO WS-B.
           COMPUTE L-R = L-X * 2.
           GOBACK.
       END FUNCTION RVBMP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4709ORD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION RVBMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-B PIC 9(15) EXTERNAL.
       01 WS-R PIC 9(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 2 TO WS-B.
           COMPUTE WS-R =
               FUNCTION SUM(WS-B * 2.0, FUNCTION RVBMP(WS-B)).
           DISPLAY "MUL=" WS-R " B=" WS-B.
           MOVE 2 TO WS-B.
           COMPUTE WS-R =
               FUNCTION SUM(WS-B + 1.0, FUNCTION RVBMP(WS-B)).
           DISPLAY "ADD=" WS-R " B=" WS-B.
           MOVE 2 TO WS-B.
           COMPUTE WS-R =
               FUNCTION MAX(WS-B * 2.0, FUNCTION RVBMP(WS-B) - 3).
           DISPLAY "MAX=" WS-R " B=" WS-B.
           MOVE 2 TO WS-B.
           COMPUTE WS-R =
               FUNCTION SUM(FUNCTION ABS(WS-B + 1.0),
                   FUNCTION RVBMP(WS-B)).
           DISPLAY "NEST=" WS-R " B=" WS-B.
           GOBACK.
       END PROGRAM PB4709ORD.
*>--- test
*> id: find_string_phrase_order
*> rules: [AR-15.3-7]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work R20 (ledger F28) - FIND-STRING's general format fixes phrase ORDER and MULTIPLICITY:
      *> argument-1 argument-2 [LAST] [[START AFTER] argument-3] [ANYCASE] (ISO 15.37.2, the underlined
      *> words). The five legal shapes below pin the positional walk; the negative fixture
      *> find-string-dangling-start-after pins the case that mattered - a START AFTER with no argument-3
      *> used to DISCARD the two written words and silently degrade to the plain two-argument form.
      *> Values derived from 15.37.4: "ABCABCABC" - first "ABC" at 1; LAST at 7; skip-one at 4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R20FSORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 H PIC X(9) VALUE "ABCABCABC".
       01 N PIC X(3) VALUE "ABC".
       01 P PIC 9.
       PROCEDURE DIVISION.
           MOVE FUNCTION FIND-STRING(H N) TO P.
           DISPLAY "PLAIN=" P.
           MOVE FUNCTION FIND-STRING(H N LAST) TO P.
           DISPLAY "LAST=" P.
           MOVE FUNCTION FIND-STRING(H N START AFTER 1) TO P.
           DISPLAY "SKIP=" P.
           MOVE FUNCTION FIND-STRING(H N 1 ANYCASE) TO P.
           DISPLAY "BARE3=" P.
           MOVE FUNCTION FIND-STRING(H N LAST ANYCASE) TO P.
           DISPLAY "BOTH=" P.
           GOBACK.
END PROGRAM R20FSORD.
*>--- test
*> id: intrinsic-phrase-word-argument
*> rules: [AR-15.3-7]
*> portable: unverified
*>---
      *> kb/Work R19 (ledger F18) - a reserved phrase word in an argument slot of a function that takes
      *> no phrase compiled with zero diagnostics and threw at RUN time; 4.2.2 obliges the indication.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R19NEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION EXP10(LEADING).
           DISPLAY R.
           STOP RUN.
*>--- test
*> id: pb124-substitute-keyword-order
*> rules: [AR-15.3-7]
*> portable: unverified
*>---
      *> ISO 15.87.2 prints [ANYCASE] [FIRST|LAST] before each pair IN THAT ORDER; FIRST ANYCASE is the
      *> reverse (kb/Work PB124, AR-15.3-7 - the old pending-flag accumulation accepted either order).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB124NG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RS PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION SUBSTITUTE("aAa" FIRST ANYCASE "a" "z") TO RS
           STOP RUN.
*>--- test
*> id: pb124-substitute-midpair-keyword
*> rules: [AR-15.3-7]
*> portable: unverified
*>---
      *> ISO 15.87.2: the phrase keywords precede the pair - a keyword BETWEEN argument-2 and argument-3
      *> is outside the format (kb/Work PB124; the old binder let it 'ride the pair').
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB124NG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RS PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION SUBSTITUTE("aAa" "a" FIRST "z") TO RS
           STOP RUN.
*>--- test
*> id: intrinsics_convert
*> rules: [AR-15.3-7, AR-15.19.3-5, AR-15.19.3-7, RV-15.19.4-2, RV-15.19.4-4, RV-15.19.4-5, FMT-15.19.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:15.19 CONVERT (2023). ANUM<->HEX (NOTE 3 a/b), HEX->BYTE (r5), NAT->ANUM HEX (r2 over UTF-16BE),
      *> and the ANUM->NAT->ANUM repertoire round-trip (r1/r3). The alphanumeric coded set is 8-bit Latin-1
      *> (code point == byte); national is UTF-16, one char/position (D-N1). See §2023:15.19.4.
      *> CS: NAT/ANUM/HEX/BYTE are §2023:8.10 CONTEXT-SENSITIVE words - reserved only where CONVERT's format
      *> permits them, so a data item NAMED one of them is legal as argument-1 (PB59 / FMT-15.19.2).
      *> D9: 15.19.3 r5's NOTE puts the ANUM-source test on the REPRESENTATION, not the class - a numeric
      *> DISPLAY item is a valid string of characters from the alphanumeric set ("005" -> its hex).
      *> AN: 15.19.4 r4 pads the SOURCE's bits trailing to a 16-bit multiple, then hexes - 8-bit "A" ->
      *> 0x41 0x00 -> national digits 4100 (the destination keyword picks the DIGIT repertoire only).
      *> BA/BN: an ANY source reads the RAW STORAGE bits (r7) - a USAGE BIT item's three bits arrive
      *> packed high-order-first, so r2 (8-bit pad) gives A0 and r4 (16-bit pad) gives A000. NOTE 3 c's
      *> "E0" is not derivable from B"101" under either rule; the rule's arithmetic decides (PB59 5b).
      *> CV: ANY over a COMP item hexes its radix-2 STORAGE bytes (258 = 0102), never its display digits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTRCONV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A   PIC X    VALUE "A".
       01 WS-HX  PIC XX   VALUE "41".
       01 WS-N   PIC N    VALUE N"A".
       01 WS-R   PIC X(8).
       01 WS-NR  PIC N(4).
       01 NAT    PIC XX   VALUE "41".
       01 WS-D   PIC 9(3) VALUE 5.
       01 WS-B   PIC 111  USAGE BIT VALUE B"101".
       01 WS-C   PIC 9(4) COMP VALUE 258.
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION CONVERT(WS-A ANUM ANUM HEX) TO WS-R.
           DISPLAY "AH=" WS-R.
           MOVE FUNCTION CONVERT(WS-HX HEX ANUM) TO WS-R.
           DISPLAY "HA=" WS-R.
           MOVE FUNCTION CONVERT(WS-HX HEX BYTE) TO WS-R.
           DISPLAY "HB=" WS-R.
           MOVE FUNCTION CONVERT(WS-N NAT ANUM HEX) TO WS-R.
           DISPLAY "NH=" WS-R.
           MOVE FUNCTION CONVERT(WS-A ANUM NAT) TO WS-NR.
           MOVE FUNCTION CONVERT(WS-NR NAT ANUM) TO WS-R.
           DISPLAY "RT=" WS-R.
           MOVE FUNCTION CONVERT(NAT HEX ANUM) TO WS-R.
           DISPLAY "CS=" WS-R.
           MOVE FUNCTION CONVERT(WS-D ANUM ANUM HEX) TO WS-R.
           DISPLAY "D9=" WS-R.
           MOVE FUNCTION CONVERT(WS-A ANUM NAT HEX) TO WS-NR.
           DISPLAY "AN=" WS-NR.
           MOVE FUNCTION CONVERT(WS-B ANY ANUM HEX) TO WS-R.
           DISPLAY "BA=" WS-R.
           MOVE FUNCTION CONVERT(WS-B ANY NAT HEX) TO WS-NR.
           DISPLAY "BN=" WS-NR.
           MOVE FUNCTION CONVERT(WS-C ANY ANUM HEX) TO WS-R.
           DISPLAY "CV=" WS-R.
           GOBACK.
       END PROGRAM INTRCONV.
*>--- test
*> id: intrinsics_trim
*> rules: [AR-15.3-7, AR-15.96.3-3, RV-15.96.4-1, RV-15.96.4-2, RV-15.96.4-3, FMT-15.96.2, AR-15.96.3-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:15.96 TRIM — delete LEADING (rule 1) / TRAILING (rule 2) / both (rule 3) characters matching the
      *> delete set. With no argument-2 the set is a space (rule 3.a, the 2014 form); an explicit single-character
      *> argument-2 (here "0") is the 2023 enhancement (Annex E.3.3 item 31). WS-S = "  HELLO   ".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTRTRIM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-S PIC X(10) VALUE "  HELLO   ".
       01 WS-Z PIC X(8)  VALUE "0042".
       01 WS-R PIC X(12).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION TRIM(WS-S) TO WS-R.
           DISPLAY "BOTH=" WS-R.
           MOVE FUNCTION TRIM(WS-S LEADING) TO WS-R.
           DISPLAY "LEAD=" WS-R.
           MOVE FUNCTION TRIM(WS-S TRAILING) TO WS-R.
           DISPLAY "TRAIL=" WS-R.
           MOVE FUNCTION TRIM(WS-Z LEADING "0") TO WS-R.
           DISPLAY "ZERO=" WS-R.
           GOBACK.
       END PROGRAM INTRTRIM.
