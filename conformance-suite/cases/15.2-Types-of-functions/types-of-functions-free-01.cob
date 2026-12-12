*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb65_boolean_expression_argument
*> rules: [GR-15.2-2, AR-15.3-3, AR-15.45.3-1, FMT-15.45.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB65 (FMT-15.45.2). ISO §2023:8.4.3.2.3 SR8: "Argument-1 shall be an
      *> identifier, a literal, a boolean expression, or an arithmetic
      *> expression"; §2023:15.3 AR3 admits for a Boolean argument "a boolean
      *> expression or literal, or an elementary boolean data item"; §2023:8.3.3.4.4
      *> GR4: "If boolean-character-1 is not specified, the literal is a
      *> zero-length literal" — B"" is a boolean literal, and §2023:15.45.4 makes
      *> INTEGER-OF-BOOLEAN of it 0. Before this the grammar's functionArgument
      *> had no boolean-expression alternative (COBOL1639 "B-AND is not
      *> defined" + a false arity error) and B"" did not lex. Expected values
      *> are the bit arithmetic: 1100 B-AND 1010 = 1000 = 8; B-OR = 1110 = 14;
      *> B-NOT 1100 = 0011 = 3; BOOLEAN-OF-INTEGER(5, 8) = 00000101, B-AND
      *> 00000111 = 00000101 (the argument list's ')' ends the argument — the
      *> following B-AND belongs to the COMPUTE, not to the numeric argument 5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB65BOOLARG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BIT-A PIC 1(4) USAGE BIT VALUE B"1100".
       01 BIT-B PIC 1(4) USAGE BIT VALUE B"1010".
       01 BR    PIC 1(8) USAGE BIT.
       01 BZ    PIC 1(4) VALUE B"".
       01 R     PIC 9(6).
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION INTEGER-OF-BOOLEAN(BIT-A B-AND BIT-B).
           DISPLAY "T1 IOB(A B-AND B)=" R.
           COMPUTE R = FUNCTION INTEGER-OF-BOOLEAN(BIT-A B-OR BIT-B).
           DISPLAY "T2 IOB(A B-OR B)=" R.
           COMPUTE R = FUNCTION INTEGER-OF-BOOLEAN(B-NOT BIT-A).
           DISPLAY "T3 IOB(B-NOT A)=" R.
           COMPUTE R = FUNCTION INTEGER-OF-BOOLEAN(BIT-A).
           DISPLAY "T4 IOB(A)=" R.
           COMPUTE R = FUNCTION INTEGER-OF-BOOLEAN(B"0111").
           DISPLAY "T5 IOB(B0111)=" R.
           COMPUTE BR = FUNCTION BOOLEAN-OF-INTEGER(5, 8) B-AND B"00000111".
           DISPLAY "T6 BOI(5 8) B-AND=" BR.
           COMPUTE R = FUNCTION INTEGER-OF-BOOLEAN(B"").
           DISPLAY "T7 IOB(B empty)=" R.
           DISPLAY "T8 VALUE B empty=[" BZ "]".
           GOBACK.
END PROGRAM PB65BOOLARG.
*>--- test
*> id: intrinsics_boolean_conv
*> rules: [GR-15.2-2, AR-15.3-3, RV-15.13.4-1, AR-15.45.3-1, RV-15.45.4-1, FMT-15.13.2, FMT-15.45.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:15.13 BOOLEAN-OF-INTEGER / §2023:15.45 INTEGER-OF-BOOLEAN — the boolean-conversion pair (P11 Step 2).
      *> Values hand-derived in docs/rearchitecture/PHASE-11-scout-notes.md (spec:boolean): §2023:15.13.4 RV1 —
      *> rightmost boolean position = low-order binary digit, zero-filled or TRUNCATED ON THE LEFT to
      *> argument-2 positions (truncation is NORMAL: Annex D.10's 544 → low-6-bits worked example); the MOVE
      *> into a longer PIC 1(n) receiver then right-zero-fills (§2023:14.6.8.6 — the OPPOSITE end). §2023:15.45.4 RV1 —
      *> the unsigned binary value of the whole bit configuration, MSB first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P11BOOLCONV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BIT-8      PIC 1(8) USAGE BIT.
       01 INT-ITEM   PIC 9(5) VALUE 544.
       01 N-3        PIC 9(3).
       01 N-5        PIC 9(5).
       PROCEDURE DIVISION.
       MAIN.
      *> §2023:15.13.4 RV1 exact fit: 5 = 101 over 8 positions, left zero-fill.
           MOVE FUNCTION BOOLEAN-OF-INTEGER(5, 8) TO BIT-8
           IF BIT-8 = B"00000101" DISPLAY "T1=OK"
              ELSE DISPLAY "T1=" BIT-8 END-IF
      *> Annex D.10: 544 = 0b1000100000 → the low 6 bits B"100000"; the MOVE into PIC 1(8)
      *> left-justifies and right-zero-fills (§2023:14.6.8.6) → B"10000000".
           MOVE FUNCTION BOOLEAN-OF-INTEGER(INT-ITEM, 6) TO BIT-8
           IF BIT-8 = B"10000000" DISPLAY "T2=OK"
              ELSE DISPLAY "T2=" BIT-8 END-IF
      *> §2023:15.45.4 RV1 MSB-first: B"10000000" = 128 (an LSB-first bug would yield 1).
           COMPUTE N-3 = FUNCTION INTEGER-OF-BOOLEAN(BIT-8)
           DISPLAY "T3=" N-3
      *> §2023:15.45.4 RV1 over a boolean literal argument (§2023:15.3 AR3).
           COMPUTE N-3 = FUNCTION INTEGER-OF-BOOLEAN(B"00000101")
           DISPLAY "T4=" N-3
      *> Round-trip identity for 0 <= n < 2^k (§2023:15.13.4 RV1 ∘ §2023:15.45.4 RV1, both unsigned MSB-first).
           COMPUTE N-5 = FUNCTION INTEGER-OF-BOOLEAN(
               FUNCTION BOOLEAN-OF-INTEGER(200, 8))
           DISPLAY "T5=" N-5
      *> §2023:15.13.4 RV1 left truncation: 256 mod 2^8 = 0 → all-zero bits.
           MOVE FUNCTION BOOLEAN-OF-INTEGER(256, 8) TO BIT-8
           IF BIT-8 = B"00000000" DISPLAY "T6=OK"
              ELSE DISPLAY "T6=" BIT-8 END-IF
           GOBACK.
END PROGRAM P11BOOLCONV.
*>--- test
*> id: max_national_result_to_an
*> rules: [GR-15.2-3]
*> portable: unverified
*>---
*> V54 (CONFORMANCE-FIX-QUEUE): FUNCTION MAX/MIN over NATIONAL arguments returns a NATIONAL result (ISO 15.59.1 /
*> 15.63.1 result-type table), so moving that result to an alphanumeric receiver is invalid (14.9.25.3 Table 16,
*> National row / AN column = No; FUNCTION DISPLAY-OF is the sanctioned narrowing). Pre-fix, MAX/MIN hardcoded an
*> Alphanumeric result category, which bypassed this guard.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGV54.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-N1 PIC N(3) VALUE N"ABC".
01 W-N2 PIC N(3) VALUE N"XYZ".
01 W-X PIC X(6).
PROCEDURE DIVISION.
MAIN.
    MOVE FUNCTION MAX(W-N1 W-N2) TO W-X.
    STOP RUN.
*>--- test
*> id: pb15-trim-national-result-to-an
*> rules: [GR-15.2-3]
*> portable: unverified
*>---
*> PB15: FUNCTION TRIM over a NATIONAL argument-1 returns a NATIONAL result (ISO 15.96.1 result-type table:
*> Alphabetic->Alphanumeric, Alphanumeric->Alphanumeric, National->National), so moving that result to an
*> alphanumeric receiver is invalid (14.9.25.3 SR10, Table 16, National row / AN column = No; FUNCTION
*> DISPLAY-OF is the sanctioned narrowing).
*>
*> TRIM IS THE ONE THAT PROVES THE CATALOG ROW ALONE IS NOT THE FIX. It has a BESPOKE bind path (the
*> LEADING/TRAILING phrase), so it builds its own bound node and never reached the generic result-type
*> resolution - the two-arm dispatch, in its silent form. Pre-fix this compiled clean.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGP15T.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-N1 PIC N(6) VALUE N"  AB  ".
01 W-X  PIC X(6).
PROCEDURE DIVISION.
MAIN.
    MOVE FUNCTION TRIM(W-N1) TO W-X.
    STOP RUN.
*>--- test
*> id: national_intrinsics
*> rules: [GR-15.2-3, AR-15.3-9, RV-15.26.4-1, RV-15.26.4-4, RV-15.66.4-1, RV-15.66.4-4, FMT-15.26.2, DOC-A.1-33]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:15.26 DISPLAY-OF / §2023:15.66 NATIONAL-OF — the sanctioned national<->alphanumeric
      *> repertoire conversions (COBOL-2002 intrinsics; P10 national wave; PB59 identity landing).
      *> The implementor-defined correspondence is the Annex A.1 item-33 TOTAL UTF-16 IDENTITY
      *> (CONFORMANCE.md section 7): both repertoires are UTF-16 one code unit per position (item 188),
      *> so ANUM->NAT (§2023:15.66.4 RV1) and NAT->ANUM (§2023:15.26.4 RV1) both always correspond. No character
      *> lacks a correspondent, so the argument-2 substitution (§2023:15.26.4 RV2) and the implementor
      *> substitution + EC-DATA-CONVERSION (§2023:15.26.4 RV3) are vacuous BY DECLARATION — the SUB legs
      *> below prove the correspondence is total AND that argument-2 is accepted-and-inert. FUNCTION
      *> LENGTH over both results proves the §2023:15.26.4 RV4 / §2023:15.66.4 RV4 lengths (character positions).
      *> The wide character below is U+4E16 (CJK, caseless) — the source file and the expected
      *> output are UTF-8 (the standard display device writes UTF-8, CONFORMANCE.md item 59).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATINTRP10N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N-SRC    PIC N(5) VALUE N"HELLO".
       01 N-WIDE   PIC N(3).
       01 N-DEST   PIC N(4).
       01 N-CMP    PIC N(2).
       01 A-SRC    PIC X(3) VALUE "XYZ".
       01 A-DEST   PIC X(6).
       01 LEN-R    PIC 9(2).
       PROCEDURE DIVISION.
       MAIN.
      *> DISPLAY-OF format 1: national item -> alphanumeric (§2023:15.26.4 RV1, identity repertoire).
           MOVE FUNCTION DISPLAY-OF(N-SRC) TO A-DEST.
           DISPLAY "DOF=" A-DEST.
      *> NATIONAL-OF format 1: alphanumeric item -> national (§2023:15.66.4 RV1, widening).
           MOVE FUNCTION NATIONAL-OF(A-SRC) TO N-DEST.
           DISPLAY "NOF=" N-DEST.
      *> Round trip over a literal, nested calls (§2023:8.4.3.2 — a function is an argument shape).
           MOVE FUNCTION DISPLAY-OF(FUNCTION NATIONAL-OF("AB")) TO A-DEST.
           DISPLAY "RT=" A-DEST.
      *> The NATIONAL-OF result IS category national (§2023:15.66.1): compares equal to an N"" literal.
           MOVE FUNCTION NATIONAL-OF("AB") TO N-CMP.
           IF N-CMP = N"AB" THEN DISPLAY "EQ=YES" ELSE DISPLAY "EQ=NO".
      *> A wide national character (U+4E16): under the item-33 total identity it HAS an
      *> alphanumeric correspondent (itself).
           MOVE N"A世B" TO N-WIDE.
      *> Argument-2 unspecified: r3 is vacuous under the total correspondence - identity, no EC.
           MOVE FUNCTION DISPLAY-OF(N-WIDE) TO A-DEST.
           DISPLAY "SUB1=" A-DEST.
      *> Argument-2 specified: accepted and inert - r2 has no character to substitute for.
           MOVE FUNCTION DISPLAY-OF(N-WIDE, "#") TO A-DEST.
           DISPLAY "SUB2=" A-DEST.
      *> Result lengths in character positions (§2023:15.50; §2023:15.26.4 RV4 / §2023:15.66.4 RV4).
           MOVE FUNCTION LENGTH(FUNCTION DISPLAY-OF(N-SRC)) TO LEN-R.
           DISPLAY "LEN-D=" LEN-R.
           MOVE FUNCTION LENGTH(FUNCTION NATIONAL-OF(A-SRC)) TO LEN-R.
           DISPLAY "LEN-N=" LEN-R.
           GOBACK.
END PROGRAM NATINTRP10N.
*>--- test
*> id: pb15-concat-national-result-to-an
*> rules: [GR-15.2-3, RV-15.18.4-2]
*> portable: unverified
*>---
*> PB15: FUNCTION CONCAT with a NATIONAL argument-1 returns a NATIONAL result, so moving it to an
*> alphanumeric receiver is invalid (14.9.25.3 SR10, Table 16).
*>
*> CONCAT'S 15.18.1 TABLE IS THE RICHEST IN 15 - it keys on CLASS AND USAGE, because a boolean or numeric
*> argument of usage NATIONAL yields a national function while the same class of usage DISPLAY yields an
*> alphanumeric one. 15.18.4 r2 states the governing rule in prose: "If argument-1 is of class or usage
*> national, the function will return a national value." That prose is also the authority for the last row of
*> the table, whose Function-type cell is EMPTY in the transcription.
*> 15.18.3 r2 makes the argument list uniform in usage, so argument-1 decides for the whole call.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGP15C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-N1 PIC N(4) VALUE N"ABCD".
01 W-N2 PIC N(4) VALUE N"EFGH".
01 W-X  PIC X(8).
PROCEDURE DIVISION.
MAIN.
    MOVE FUNCTION CONCAT(W-N1 W-N2) TO W-X.
    STOP RUN.
*>--- test
*> id: pb124-sqrt-index-function
*> rules: [GR-15.2-6, AR-15.3-10]
*> portable: unverified
*>---
      *> ISO 15.84.3 r1 requires class NUMERIC; 15.2 item 6 makes MAX over index arguments an INDEX
      *> function, class index - which 8.5.2.1 Table 2 keeps apart from Numeric. The nested result's
      *> storage category folded to numeric and the screen admitted it (kb/Work PB124 wave 5b,
      *> AR-15.3-10's argument-side twin of the same fold).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB124NG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IX1 USAGE INDEX.
       01 IX2 USAGE INDEX.
       01 R PIC 9(9).
       01 RS PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION SQRT(FUNCTION MAX(IX1 IX2))
           STOP RUN.
*>--- test
*> id: pb124_index_function
*> rules: [GR-15.2-6, AR-15.3-5]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB124 wave 5b (GR-15.2-6 / AR-15.3-5 / AR-15.3-10) — INDEX functions. ISO 15.2 item 6:
      *> "Index functions. These are of the class and category index." MAX/MIN over index arguments is one
      *> (15.59.1's Index result row); its result participates where class index may — a relation condition
      *> (8.8.4.2's index comparison compares occurrence numbers) — and nowhere else: the negatives
      *> pb124-move-index-function / pb124-sqrt-index-function pin the MOVE (14.9.25.3 SR1) and the nested
      *> class-numeric argument (15.84.3 r1) rejections. Both the bare and the SUBSCRIPTED index-item forms
      *> select the Index result row (the adjudication's only-bare-matches concern measured false here).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB124IF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TIX.
          05 IXE USAGE INDEX OCCURS 2 TIMES.
       01 T.
          05 E PIC X OCCURS 5 TIMES INDEXED BY XI.
       01 IX1 USAGE INDEX.
       01 IX2 USAGE INDEX.
       PROCEDURE DIVISION.
       MAIN.
           SET XI TO 2
           SET IX1 TO XI
           SET XI TO 5
           SET IX2 TO XI
           IF FUNCTION MAX(IX1 IX2) = IX2
               DISPLAY "REL OK" ELSE DISPLAY "REL BAD" END-IF
           IF FUNCTION MIN(IX1 IX2) = IX1
               DISPLAY "MIN OK" ELSE DISPLAY "MIN BAD" END-IF
           SET XI TO 3
           SET IXE(1) TO XI
           SET XI TO 4
           SET IXE(2) TO XI
           IF FUNCTION MAX(IXE(1) IXE(2)) = IXE(2)
               DISPLAY "SUB OK" ELSE DISPLAY "SUB BAD" END-IF
           GOBACK.
END PROGRAM PB124IF.
