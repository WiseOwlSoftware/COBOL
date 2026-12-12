      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1655_all_literal_refmod_receiver
      *> rules: [GR-8.3.3.6.4-2]
      *> accept: [85]
      *>---
      *> kb/Work PB1655 - MOVE ALL literal-1 TO a reference-modified receiver.
      *> ISO 8.3.3.6.4 GR2: the string of characters of a figurative
      *> constant "is repeated character by character until the size of the
      *> resultant string is greater than or equal to the number of character
      *> positions in the associated data item", then truncated from the
      *> right to that size; 8.4.3.3.4 GR5 makes a reference-modified
      *> identifier that data item. The slice length may be known only at
      *> run time (a variable leftmost, the omitted-length form), so the
      *> repetition happens at run time. Before the fix the literal was
      *> stored ONCE and the rest of the slice space-filled.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1655ALR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(9) VALUE ALL "-".
       01 G.
          05 G1 PIC X(3) VALUE "GGG".
          05 G3.
             10 G31 PIC X(2) VALUE "PQ".
             10 G32 PIC X(2) VALUE "RS".
       66 RALL RENAMES G1 THRU G3.
       01 NUM6 PIC 9(6) VALUE 111111.
       01 P PIC 9 VALUE 3.
       01  NUM6-E PIC ZZZZZ9.
       PROCEDURE DIVISION.
       MAIN.
      *> A one-character literal fills every position of the slice.
           MOVE ALL "*" TO T(7:3).
           DISPLAY "T1=[" T "]".
      *> A two-character literal repeats and is truncated from the right.
           MOVE ALL "-" TO T.
           MOVE ALL "AB" TO T(P:5).
           DISPLAY "T2=[" T "]".
      *> The omitted-length form: the slice runs to the end of the item.
           MOVE ALL "-" TO T.
           MOVE ALL "xy" TO T(4:).
           DISPLAY "T3=[" T "]".
      *> A group slice and a RENAMES-alias slice.
           MOVE ALL "*" TO G(4:3).
           DISPLAY "G1=[" G "]".
           MOVE ALL "#" TO RALL(2:3).
           DISPLAY "G2=[" G "]".
      *> A slice of a numeric DISPLAY item is alphanumeric (8.4.3.3.4 GR6).
           MOVE ALL "12" TO NUM6(2:3).
           MOVE NUM6 TO NUM6-E
           DISPLAY "N1=[" NUM6-E "]".
           EXIT PROGRAM.
       END PROGRAM PB1655ALR.
      *>--- test
      *> id: pb1910_value_all_literal_redefined_record
      *> rules: [GR-8.3.3.6.4-2]
      *> accept: [85, 2002, 2014, 2023]
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1910VA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> ISO 8.3.3.6.4 GR2 - "when this figurative constant is associated
      *> with a data item ... the string of characters is repeated
      *> character by character until the size of the resultant string
      *> is greater than or equal to the number of character positions in
      *> the associated data item" (cite.py --check 8.3.3.6.4 -> 2) OK).
      *> A Format-6 VALUE ALL literal-1 is that rule's string, so
      *> PIC X(6) VALUE ALL "." holds six periods whether or not another
      *> description REDEFINES the record.  The record-struct lane did;
      *> the image-backed lane (a record that is the base of a REDEFINES)
      *> seeded the parse text ALL"." instead.
       01 PLAIN.
          05 P1 PIC 9(2) VALUE 12.
          05 P2 PIC X(6) VALUE ALL ".".
       01 BASE.
          05 B1 PIC 9(2) VALUE 12.
          05 B2 PIC X(6) VALUE ALL ".".
          05 B3 PIC X(4) VALUE ALL "ab".
          05 B4 PIC X(3) VALUE ALL SPACES.
       01 ALIAS REDEFINES BASE.
          05 FILLER PIC X(2).
          05 A2 PIC X(6).
          05 A3 PIC X(4).
          05 A4 PIC X(3).
       PROCEDURE DIVISION.
       PB4305-LEAD.
           DISPLAY "PLAIN=[" PLAIN "]"
           DISPLAY "BASE=[" BASE "]"
           DISPLAY "ALIAS-A2=[" A2 "]"
           DISPLAY "ALIAS-A3=[" A3 "]"
           EXIT PROGRAM.
       END PROGRAM PB1910VA.
      *>--- test
      *> id: pb7005_all_literal_opposite_literal_2002
      *> rules: [GR-8.3.3.6.4-2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB7005 - ALL literal opposite a literal from 2002.
      *> §2002:8.3.1.2.5.3 GR2b (cite.py: OK) repeats a figurative
      *> constant specified "in association with a data item, literal,
      *> or intermediate result" to the character positions of that
      *> literal (§2023:8.3.3.6.4 GR2 the same). So ALL "AB" opposite
      *> "ABAB" is "ABAB": F1 and F2 EQ (a relation of two literals is
      *> only warned, not refused); F3 EQ; F4 EQ (W1 is a data item);
      *> F5 NE ("ABAB" against a space repeated to four is "    ").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7005B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W1 PIC X(4) VALUE "ABAB".
       PROCEDURE DIVISION.
       MAIN-P.
           IF "ABAB" = ALL "AB" DISPLAY "F1 EQ" ELSE DISPLAY "F1 NE".
           IF ALL "AB" = "ABAB" DISPLAY "F2 EQ" ELSE DISPLAY "F2 NE".
           IF "AB" = ALL "AB" DISPLAY "F3 EQ" ELSE DISPLAY "F3 NE".
           IF W1 = ALL "AB" DISPLAY "F4 EQ" ELSE DISPLAY "F4 NE".
           IF "ABAB" = SPACE DISPLAY "F5 EQ" ELSE DISPLAY "F5 NE".
           GOBACK.
       END PROGRAM PB7005B.
      *>--- test
      *> id: pb6256_figurative_zero_numeric_relation
      *> rules: [GR-8.3.3.6.4-4]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB6256 - a relation against figurative ZERO is the
      *> SAME comparison as the relation against the numeric
      *> literal 0.
      *> §2023:8.3.3.6.4 GR4: "The zero format represents the
      *> numeric value '0', one or more of the boolean character
      *> '0', or one or more of the character '0' in the computer's
      *> runtime coded character set, depending on context."
      *> Opposite a numeric operand the context is numeric, so ZERO
      *> is the numeric value 0.
      *> §2023:8.8.4.2.4: "For operands whose class is numeric, a
      *> comparison is made with respect to the algebraic value of
      *> the operands regardless of the manner in which their usage
      *> is described." and "When native arithmetic is in effect,
      *> comparison proceeds by the rules of native arithmetic."
      *> Each leg can fail on its own arm of the one numeric
      *> comparison: the exact wide product 1E60 (past the Int128
      *> carrier) was a fatal size error against ZERO; the SDIDI
      *> function value 0.5 must keep its fraction; an unsigned
      *> 16-byte COMP-5 holding 2^128-1 was a C# overload
      *> ambiguity; a native BINARY-LONG or FLOAT-LONG operand
      *> takes the native arm.
      *> Expected values: A*A = 1E60 > 0; A*NEG = -1E60 < 0;
      *> NUMVAL("0.5") = 0.5 > 0; U = 0.5 > 0; UBIG = 2^128-1 > 0;
      *> UZ = 0; BL = 0; BLN = -3 < 0; FL = 0; FLP = 0.25 > 0.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6256ZERO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A    PIC 9(30)  VALUE 100000000000000000000000000000.
       01 NEG  PIC S9(30) VALUE -100000000000000000000000000000.
       01 T    PIC X(3)   VALUE "0.5".
       01 U    PIC 9V9    VALUE 0.5.
       01 BL   BINARY-LONG VALUE 0.
       01 BLN  BINARY-LONG VALUE -3.
       01 FL   FLOAT-LONG VALUE 0.
       01 FLP  FLOAT-LONG VALUE 0.25.
       01 UBIG PIC 9(31) COMP-5.
       01 UZ   PIC 9(31) COMP-5 VALUE 0.
       PROCEDURE DIVISION.
           MOVE FUNCTION HIGHEST-ALGEBRAIC(UBIG) TO UBIG
           IF A * A = ZERO
               DISPLAY "WIDE-EQ-ZERO TRUE"
           ELSE
               DISPLAY "WIDE-EQ-ZERO FALSE"
           END-IF
           IF A * A = 0
               DISPLAY "WIDE-EQ-0 TRUE"
           ELSE
               DISPLAY "WIDE-EQ-0 FALSE"
           END-IF
           IF A * A > ZERO
               DISPLAY "WIDE-GT-ZERO TRUE"
           ELSE
               DISPLAY "WIDE-GT-ZERO FALSE"
           END-IF
           IF ZERO < A * A
               DISPLAY "ZERO-LT-WIDE TRUE"
           ELSE
               DISPLAY "ZERO-LT-WIDE FALSE"
           END-IF
           IF A * NEG < ZERO
               DISPLAY "NEGWIDE-LT-ZERO TRUE"
           ELSE
               DISPLAY "NEGWIDE-LT-ZERO FALSE"
           END-IF
           IF FUNCTION NUMVAL(T) = ZERO
               DISPLAY "NUMVAL-EQ-ZERO TRUE"
           ELSE
               DISPLAY "NUMVAL-EQ-ZERO FALSE"
           END-IF
           IF FUNCTION NUMVAL(T) > ZERO
               DISPLAY "NUMVAL-GT-ZERO TRUE"
           ELSE
               DISPLAY "NUMVAL-GT-ZERO FALSE"
           END-IF
           IF U = ZERO
               DISPLAY "U-EQ-ZERO TRUE"
           ELSE
               DISPLAY "U-EQ-ZERO FALSE"
           END-IF
           IF UBIG = ZERO
               DISPLAY "UWIDE-EQ-ZERO TRUE"
           ELSE
               DISPLAY "UWIDE-EQ-ZERO FALSE"
           END-IF
           IF UBIG = 0
               DISPLAY "UWIDE-EQ-0 TRUE"
           ELSE
               DISPLAY "UWIDE-EQ-0 FALSE"
           END-IF
           IF ZERO < UBIG
               DISPLAY "ZERO-LT-UWIDE TRUE"
           ELSE
               DISPLAY "ZERO-LT-UWIDE FALSE"
           END-IF
           IF UZ = ZERO
               DISPLAY "UZERO-EQ-ZERO TRUE"
           ELSE
               DISPLAY "UZERO-EQ-ZERO FALSE"
           END-IF
           IF BL = ZERO
               DISPLAY "BINLONG-EQ-ZERO TRUE"
           ELSE
               DISPLAY "BINLONG-EQ-ZERO FALSE"
           END-IF
           IF BLN < ZERO
               DISPLAY "BINLONG-LT-ZERO TRUE"
           ELSE
               DISPLAY "BINLONG-LT-ZERO FALSE"
           END-IF
           IF FL = ZERO
               DISPLAY "FLOAT-EQ-ZERO TRUE"
           ELSE
               DISPLAY "FLOAT-EQ-ZERO FALSE"
           END-IF
           IF FLP > ZERO
               DISPLAY "FLOAT-GT-ZERO TRUE"
           ELSE
               DISPLAY "FLOAT-GT-ZERO FALSE"
           END-IF
           EVALUATE A * A
               WHEN ZERO
                   DISPLAY "EVALUATE-WIDE ZERO"
               WHEN OTHER
                   DISPLAY "EVALUATE-WIDE OTHER"
           END-EVALUATE
           GOBACK.
       END PROGRAM PB6256ZERO.
      *>--- test
      *> id: pb6256_figurative_zero_wide_item_1985
      *> rules: [GR-8.3.3.6.4-4]
      *> portable: unverified
      *>---
      *> kb/Work PB6256 negative: the wide-item relation against
      *> ZERO is a 2002 program. COBOL-85 limits a fixed-point item
      *> to 18 places (COBOL0802), so the 30-place item the golden
      *> pb6256_figurative_zero_numeric_relation compares to ZERO
      *> is refused at --std 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6256ZNEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A    PIC 9(30) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF A * A = ZERO
               DISPLAY "ZERO"
           END-IF
           STOP RUN.
      *>--- test
      *> id: pb51_compute_figurative_zero
      *> rules: [GR-8.3.3.6.4-4, GR-14.9.8.4-2]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO 8.8.1.1: "An arithmetic expression may be an identifier referencing
      *> a numeric data item, a numeric literal, THE FIGURATIVE CONSTANT ZERO
      *> (ZEROS, ZEROES), …" — so `COMPUTE <numeric> = ZERO` is arithmetic-
      *> expression-1 of 14.9.8 Format 1, and 8.3.3.6.4 GR4 makes the figurative
      *> "the numeric value '0' … depending on context", a numeric receiver being
      *> exactly that context.
      *>
      *> IT WAS REJECTED (fix-queue PB51) with "a boolean COMPUTE expression
      *> shall not consist solely of an ALL literal (14.9.8 Format 2 SR3)" — a
      *> diagnostic naming a construct the source does not contain. A bare ZERO
      *> is adjacent to no operator or paren, so ZeroTokenRewriter leaves it
      *> figurative and Format 1's arithmeticExpression cannot match it; the
      *> parser takes Format 2, whose valueOperand leaf admits the figurative,
      *> and BindBoolExpr then normalises it to the same node ALL B"0" produces.
      *>
      *> The fix is the MIRROR of the F1->F2 re-route the binder already carried:
      *> a Format-2 parse whose source is a bare ZERO and whose receiver is not
      *> boolean is Format 1. The test is on the PARSE TREE, because the bound
      *> node has already lost the distinction.
      *>
      *> ⚙ MEASURED SCOPE: every other arithmetic position already accepted a
      *> bare ZERO — ADD/SUBTRACT/MULTIPLY, the GIVING forms, IF and MOVE each
      *> have their own operand rules admitting the figurative. COMPUTE is the
      *> one verb whose RHS is a bare arithmeticExpression, which is why this is
      *> a targeted re-route and not a grammar change.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB51COMPZERO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC S9(4)V99 VALUE 7.
       01 I PIC S9(4) VALUE 3.
       PROCEDURE DIVISION.
       MAIN.
      *> 1-3 — all three spellings of the Format-1 figurative (8.3.3.6.2).
           COMPUTE N = ZERO.
           DISPLAY "01-ZERO=" N.
           MOVE 7 TO N.
           COMPUTE N = ZEROS.
           DISPLAY "02-ZEROS=" N.
           MOVE 7 TO N.
           COMPUTE N = ZEROES.
           DISPLAY "03-ZEROES=" N.
      *> 4-5 — the re-route preserves the statement's other phrases.
           MOVE 7 TO N.
           COMPUTE N ROUNDED = ZERO.
           DISPLAY "04-ROUNDED=" N.
           MOVE 7 TO N.
           COMPUTE N = ZERO ON SIZE ERROR DISPLAY "SIZE" END-COMPUTE.
           DISPLAY "05-SIZEERR=" N.
      *> 6 — multiple receivers still take the value.
           MOVE 7 TO N.
           COMPUTE N I = ZERO.
           DISPLAY "06-MULTI=" N " " I.
      *> 7-9 — the CONTROLS. A bare ZERO already worked in every other
      *> arithmetic position, and must keep working.
           COMPUTE N = ZERO + 3.
           DISPLAY "07-ZERO-PLUS=" N.
           MOVE 7 TO N.
           ADD ZERO TO N.
           DISPLAY "08-ADD-ZERO=" N.
           MOVE ZERO TO N.
           DISPLAY "09-MOVE-ZERO=" N.
           GOBACK.
       END PROGRAM PB51COMPZERO.
      *>--- test
      *> id: l1c10_figurative_code_values
      *> rules: [GR-8.3.3.6.4-5, DOC-A.1-74, GR-8.3.3.6.4-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:8.3.3.6.4 GR1 — documented code values of ZERO SPACE QUOTE
      *>
      *> Row pinned: DOC-A.1-74 (both coded character sets); also
      *> GR-8.3.3.6.4-5 (space) and GR-8.3.3.6.4-8 (quote, first
      *> sentence) in the national context.
      *>  GR1 "When a figurative constant is used in a context
      *>    requiring national characters, the figurative constant
      *>    represents a national character value. ... the character
      *>    value representation of the figurative constant ZERO
      *>    (ZEROS, ZEROES), SPACE (SPACES), and QUOTE (QUOTES) is the
      *>    value of the character '0', space, and '"', respectively
      *>    ... The implementor shall specify the unique
      *>    representation of ZERO, SPACE, and QUOTE in the computer's
      *>    alphanumeric and national coded character sets."
      *>  docs/CONFORMANCE.md DOC-A.1-74 specifies it: SPACE U+0020,
      *>  ZERO U+0030, QUOTE U+0022; alphanumeric image 0x20/0x30/
      *>  0x22, national code unit 0x0020/0x0030/0x0022; FUNCTION
      *>  ORD 33/49/35 for PIC X and PIC N alike (no PROGRAM
      *>  COLLATING SEQUENCE).
      *> cite.py --check:
      *>  OK  §2023:8.3.3.6.4 GR1  (General rules)
      *>  OK  §2023:8.3.3.6.4 GR5  (General rules)
      *>  OK  §2023:8.3.3.6.4 GR8  (General rules)
      *>  OK  §2023:8.3.3.2.4 GR4  (General rules)   X"hh" bit configuration
      *>  OK  §2023:8.3.3.5.4 GR4  (General rules)   NX"hhhh" bit config.
      *>  OK  §2023:15.70.4 RV1  (Returned value rules)  ORD alphanumeric
      *>  OK  §2023:15.70.4 RV2  (Returned value rules)  ORD national
      *>
      *> Derivation of each expected line (8.3.3.2.4 GR4 / 8.3.3.5.4
      *> GR4 make X"20" etc. exactly the documented bit patterns, so
      *> equality is true only for the documented representation):
      *>  AN-SP=Y AN-ZR=Y AN-QT=Y   X(3) after MOVE SPACE / ZERO /
      *>       QUOTE equals X"202020" / X"303030" / X"222222".
      *>  NA-SP=Y NA-ZR=Y NA-QT=Y   N(3) (national context, GR1)
      *>       equals NX"002000200020" / NX"0030..." / NX"0022...".
      *>  ORD-X=033 049 035          ORD of PIC X holding each.
      *>  ORD-N=033 049 035          ORD of PIC N holding each.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C10B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X3 PIC X(3).
       01 N3 PIC N(3).
       01 X1 PIC X.
       01 N1 PIC N.
       01 R1 PIC X VALUE "N".
       01 R2 PIC X VALUE "N".
       01 R3 PIC X VALUE "N".
       01 O1 PIC 999.
       01 O2 PIC 999.
       01 O3 PIC 999.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE SPACE TO X3.
           IF X3 = X"202020" MOVE "Y" TO R1.
           MOVE ZERO TO X3.
           IF X3 = X"303030" MOVE "Y" TO R2.
           MOVE QUOTE TO X3.
           IF X3 = X"222222" MOVE "Y" TO R3.
           DISPLAY "AN-SP=" R1 " AN-ZR=" R2 " AN-QT=" R3.
           MOVE "N" TO R1 R2 R3.
           MOVE SPACE TO N3.
           IF N3 = NX"002000200020" MOVE "Y" TO R1.
           MOVE ZERO TO N3.
           IF N3 = NX"003000300030" MOVE "Y" TO R2.
           MOVE QUOTE TO N3.
           IF N3 = NX"002200220022" MOVE "Y" TO R3.
           DISPLAY "NA-SP=" R1 " NA-ZR=" R2 " NA-QT=" R3.
           MOVE SPACE TO X1.
           MOVE FUNCTION ORD (X1) TO O1.
           MOVE ZERO TO X1.
           MOVE FUNCTION ORD (X1) TO O2.
           MOVE QUOTE TO X1.
           MOVE FUNCTION ORD (X1) TO O3.
           DISPLAY "ORD-X=" O1 " " O2 " " O3.
           MOVE SPACE TO N1.
           MOVE FUNCTION ORD (N1) TO O1.
           MOVE ZERO TO N1.
           MOVE FUNCTION ORD (N1) TO O2.
           MOVE QUOTE TO N1.
           MOVE FUNCTION ORD (N1) TO O3.
           DISPLAY "ORD-N=" O1 " " O2 " " O3.
           GOBACK.
       END PROGRAM L1C10B.
      *>--- test
      *> id: l1c10_figurative_space_quote_zero_chars
      *> rules: [GR-8.3.3.6.4-5, GR-8.3.3.6.4-8, DOC-A.1-74, 1985-GR-IV.4.2.2.2.3-2, 1985-GR-IV.4.2.2.2.3-5, GR-8.3.3.6.4-1]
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
      *> ISO §2023:8.3.3.6.4 GR5/GR8/GR1 — SPACE QUOTE ZERO char values
      *>
      *> Rows pinned: GR-8.3.3.6.4-5, GR-8.3.3.6.4-8 (first
      *> sentence), DOC-A.1-74 (alphanumeric half, --std 85).
      *>  GR5 "The space format represents one or more of the
      *>    character space in the computer's runtime coded
      *>    character set."
      *>  GR8 "The quote format represents one or more of the
      *>    quotation mark character ' " ' in the computer's
      *>    runtime coded character set."
      *>  GR1 "the character value representation of the figurative
      *>    constant ZERO (ZEROS, ZEROES), SPACE (SPACES), and QUOTE
      *>    (QUOTES) is the value of the character '0', space, and
      *>    '"', respectively ... The implementor shall specify the
      *>    unique representation". docs/CONFORMANCE.md DOC-A.1-74:
      *>    SPACE U+0020, ZERO U+0030, QUOTE U+0022; with no PROGRAM
      *>    COLLATING SEQUENCE, FUNCTION ORD gives 33 / 49 / 35.
      *> cite.py --check:
      *>  OK  §2023:8.3.3.6.4 GR5  (General rules)
      *>  OK  §2023:8.3.3.6.4 GR8  (General rules)
      *>  OK  §2023:8.3.3.6.4 GR1  (General rules)
      *>  OK  §2023:8.3.3.6.4 GR2  (General rules)   fill fixed-length item
      *>  OK  §2023:8.3.3.6.4 GR3  (General rules)   b) one char in DISPLAY
      *>  OK  §2023:8.3.3.5.3 SR3  (Syntax rules)    "" in a literal is one "
      *>  OK  §2023:15.70.4 RV1  (Returned value rules)  ORD position
      *>
      *> Derivation of each expected line:
      *>  SP=[   ]   MOVE SPACE to X(3): GR2 repeats the one-char
      *>             string to 3 positions; GR5 makes it space.
      *>  SP1=[ ]    DISPLAY SPACE: GR3 b) one char; GR5 space.
      *>  SPEQ=Y     X3 = "   " (literal of three spaces).
      *>  QT=["""]   MOVE QUOTE to X(3): GR2 + GR8, three '"'.
      *>  QT1=["]    DISPLAY QUOTE: GR3 b) one '"'.
      *>  QTEQ=Y     X3 = """""""": 8.3.3.5.3 SR3 makes each "" one
      *>             '"', so the literal content is three '"'.
      *>  ZR=[000]   MOVE ZERO to X(3): GR1/GR4 the character '0'.
      *>  ZREQ=Y     X3 = "000".
      *>  ORD= 33  33  49  35   ORD of X(1) holding the literal " ",
      *>             then SPACE, ZERO, QUOTE: the DOC-A.1-74 values
      *>             33/49/35; the first two equal proves SPACE is the
      *>             same character as the literal space.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C10A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X3 PIC X(3).
       01 X1 PIC X.
       01 O1 PIC 999.
       01 O2 PIC 999.
       01 O3 PIC 999.
       01 O4 PIC 999.
       01  O1-E PIC ZZ9.
       01  O2-E PIC ZZ9.
       01  O3-E PIC ZZ9.
       01  O4-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE SPACE TO X3.
           DISPLAY "SP=[" X3 "]".
           DISPLAY "SP1=[" SPACE "]".
           IF X3 = "   " DISPLAY "SPEQ=Y" ELSE DISPLAY "SPEQ=N".
           MOVE QUOTE TO X3.
           DISPLAY "QT=[" X3 "]".
           DISPLAY "QT1=[" QUOTE "]".
           IF X3 = """""""" DISPLAY "QTEQ=Y" ELSE DISPLAY "QTEQ=N".
           MOVE ZERO TO X3.
           DISPLAY "ZR=[" X3 "]".
           IF X3 = "000" DISPLAY "ZREQ=Y" ELSE DISPLAY "ZREQ=N".
           MOVE " " TO X1.
           COMPUTE O1 = FUNCTION ORD (X1).
           MOVE SPACE TO X1.
           COMPUTE O2 = FUNCTION ORD (X1).
           MOVE ZERO TO X1.
           COMPUTE O3 = FUNCTION ORD (X1).
           MOVE QUOTE TO X1.
           COMPUTE O4 = FUNCTION ORD (X1).
           MOVE O1 TO O1-E
           MOVE O2 TO O2-E
           MOVE O3 TO O3-E
           MOVE O4 TO O4-E
           DISPLAY "ORD=" O1-E " " O2-E " " O3-E " " O4-E.
           EXIT PROGRAM.
       END PROGRAM L1C10A.
      *>--- test
      *> id: pb1759_high_value_record_round_trip_85
      *> rules: [GR-8.3.3.6.4-6]
      *> accept: [85, 2002]
      *> portable: unverified
      *>---
      *> kb/Work PB6842: NOT PORTABLE. The test pins WiseOwl's HIGH-VALUE (U+FFFF) and the bytes a record carries for it.
      *> HIGH-VALUE is "the character that has the highest ordinal position in the program collating sequence"
      *> (§1985:IV.4.2.2.2.3 GR3), the implementor's unless the program fixes the sequence, and the record bytes of a
      *> computational item are the implementor's (§1985:VI.5.14.4 GR4).
      *>
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1759RT.
      *> kb/Work PB1759 (owner decisions R51/R52; design
      *> FILES_DESIGN D29) - HIGH-VALUE IS U+FFFF, THE
      *> HIGHEST OF THE 65,536 NATIVE CHARACTERS (§2023:8.3.3.6.4 GR6:
      *> "the character ... that has the highest ordinal position in
      *> the runtime collating sequence"), AND IT CROSSES THE ONE-BYTE
      *> RECORD MEDIUM AS THE BYTE X'FF' BY THE STORAGE-BYTE LAW: BYTE
      *> X'FF' IS U+FFFF, EVERY OTHER BYTE b IS U+00bb.
      *>
      *> WHY EACH LEG CAN FAIL:
      *>  WS-EQ    - MOVE HIGH-VALUES TO A GROUP WITH A COMP FIELD,
      *>             THEN IF GROUP = HIGH-VALUES: NOTHING ALTERED THE
      *>             CHARACTERS THE MOVE STORED (§2023:14.9.25), SO EQUAL.
      *>             A BINARY LEAF THAT RE-IMAGED ITS FF BYTES AS
      *>             U+00FF WOULD PRINT WS-NE.
      *>  SQ-*     - SEQUENTIAL: WRITE, READ BACK, STILL HIGH-VALUES;
      *>             THE COMP FIELD READS THE SAME BYTES AS -1.
      *>  RL-*     - RELATIVE, WITH A REDEFINES NUMERIC VIEW OF THE
      *>             SAME RECORD AREA: -1.
      *>  IX-*     - INDEXED: A HIGH-VALUES KEY SORTS AFTER "ZZZZ"
      *>             (§2023:12.4.5.7 - THE KEY ORDER IS THE COLLATING
      *>             SEQUENCE), AND A RANDOM READ FINDS IT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ ASSIGN TO "pb1759rt-s.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
           SELECT RL ASSIGN TO "pb1759rt-r.dat"
               ORGANIZATION IS RELATIVE ACCESS IS RANDOM
               RELATIVE KEY IS RK FILE STATUS IS FS.
           SELECT IX ASSIGN TO "pb1759rt-i.dat"
               ORGANIZATION IS INDEXED ACCESS IS DYNAMIC
               RECORD KEY IS IK FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD SQ.
       01 SREC.
          05 SA PIC X(3).
          05 SB PIC S9(4) COMP.
       FD RL.
       01 RREC PIC X(6).
       01 RRECN.
          05 RN PIC S9(4) COMP.
          05 FILLER PIC X(4).
       FD IX.
       01 IREC.
          05 IK PIC X(4).
          05 IB PIC S9(4) COMP.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 RK PIC 9(4).
       01 WREC.
          05 WA PIC X(3).
          05 WB PIC S9(4) COMP.
       01  IB-E PIC +9999.
       PROCEDURE DIVISION.
       MAIN.
           MOVE HIGH-VALUES TO WREC.
           IF WREC = HIGH-VALUES DISPLAY "WS-EQ" ELSE DISPLAY "WS-NE".
           OPEN OUTPUT SQ.
           MOVE HIGH-VALUES TO SREC.
           WRITE SREC.
           DISPLAY "SQ-W=" FS.
           CLOSE SQ.
           OPEN INPUT SQ.
           MOVE SPACES TO SREC.
           READ SQ AT END CONTINUE END-READ
           .
           IF SREC = HIGH-VALUES DISPLAY "SQ-R=" FS " HV"
           ELSE DISPLAY "SQ-R=" FS " NOT-HV".
           IF SB = -1 DISPLAY "SQ-B=-1" ELSE DISPLAY "SQ-B-WRONG".
           CLOSE SQ.
           OPEN OUTPUT RL.
           MOVE 1 TO RK.
           MOVE HIGH-VALUES TO RREC.
           WRITE RREC INVALID KEY CONTINUE END-WRITE
           .
           DISPLAY "RL-W=" FS.
           CLOSE RL.
           OPEN INPUT RL.
           MOVE 1 TO RK.
           MOVE SPACES TO RREC.
           READ RL INVALID KEY CONTINUE END-READ
           .
           IF RREC = HIGH-VALUES DISPLAY "RL-R=" FS " HV"
           ELSE DISPLAY "RL-R=" FS " NOT-HV".
           IF RN = -1 DISPLAY "RL-N=-1" ELSE DISPLAY "RL-N-WRONG".
           CLOSE RL.
           OPEN OUTPUT IX.
           MOVE HIGH-VALUES TO IREC.
           WRITE IREC INVALID KEY CONTINUE END-WRITE
           .
           MOVE "ZZZZ" TO IK.
           MOVE 7 TO IB.
           WRITE IREC INVALID KEY CONTINUE END-WRITE
           .
           DISPLAY "IX-W=" FS.
           CLOSE IX.
           OPEN INPUT IX.
           MOVE LOW-VALUES TO IK.
           START IX KEY IS NOT LESS THAN IK
               INVALID KEY CONTINUE END-START.
           READ IX NEXT RECORD AT END CONTINUE END-READ
           .
           MOVE IB TO IB-E
           DISPLAY "IX-1=" IK " " IB-E.
           READ IX NEXT RECORD AT END CONTINUE END-READ
           .
           IF IK = HIGH-VALUES
           MOVE IB TO IB-E
           DISPLAY "IX-2=HV " IB-E
           ELSE DISPLAY "IX-2=NOT-HV".
           MOVE HIGH-VALUES TO IK.
           READ IX KEY IS IK INVALID KEY CONTINUE END-READ
           .
           IF IREC = HIGH-VALUES DISPLAY "IX-K=" FS " HV"
           ELSE DISPLAY "IX-K=" FS " NOT-HV".
           CLOSE IX.
           EXIT PROGRAM.
       END PROGRAM PB1759RT.
      *>--- test
      *> id: pb1759_high_value_is_the_highest_native_character
      *> rules: [GR-8.3.3.6.4-6, GR-12.3.7.4-10]
      *> accept: [2002, 2023]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1759HV.
      *> kb/Work PB1759 / PB1093 (owner decision R52) - HIGH-VALUE IS
      *> THE HIGHEST CHARACTER OF THE NATIVE SEQUENCE, WHOSE 65,536
      *> CHARACTERS ARE THE UTF-16 CODE UNITS (DOC-A.1-31/-188):
      *>  §2023:8.3.3.6.4 GR6 - "the high-value format represents the
      *>  character ... that has the highest ordinal position in the
      *>  runtime collating sequence" - U+FFFF, ORDINAL 65536 (§2023:15.70
      *>  ORD: "The lowest ordinal position is 1").
      *> WHY EACH LEG CAN FAIL:
      *>  ORD-HV  - 65536; U+00FF (THE OLD PIN) WAS 256.
      *>  WIDE    - CHAR(20001) = U+4E20 IS BELOW HIGH-VALUE; THE OLD
      *>            PIN PUT EVERY CHARACTER ABOVE U+00FF ABOVE IT.
      *>  NAT     - THE NATIONAL HIGH-VALUE IS U+FFFF TOO (NX"FFFF").
      *>  XFF     - THE LITERAL X"FF" IS THE BYTE 0xFF, I.E. U+FFFF,
      *>            THE SAME CHARACTER AS HIGH-VALUE (STORAGE-BYTE
      *>            LAW, KB/WORK PB2919); THE CHARACTER U+00FF IS
      *>            THE LITERAL OF Y-UMLAUT AND IS NOT HIGH-VALUE.
      *>  COMP    - A GROUP MOVE OF HIGH-VALUES OVER A COMP-5 FIELD
      *>            KEEPS ITS CHARACTERS: THE FIELD HOLDS X'FFFF' (-1)
      *>            AND THE GROUP STILL EQUALS HIGH-VALUES.
      *>  CLASS   - IN SPECIAL-NAMES HIGH-VALUE IS THE NATIVE EXTREME
      *>            (§2023:12.3.7.4 GR10): CLASS HVC IS HIGH-VALUE HOLDS
      *>            CHAR(65536) = U+FFFF AND NOT CHAR(256) = U+00FF.
      *>  YUML    - THE ACCEPTED COST (DOC-A.1-31): A REAL U+00FF THAT
      *>            PASSES THROUGH A ONE-BYTE RECORD MEDIUM SHARES THE
      *>            BYTE X'FF' AND READS BACK AS HIGH-VALUE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS HVC IS HIGH-VALUE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ ASSIGN TO "pb1759hv-s.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD SQ.
       01 SREC PIC X(2).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 XA PIC X.
       01 NA PIC N.
       01 G.
          05 GA PIC X(2).
          05 GB PIC S9(4) COMP-5.
       PROCEDURE DIVISION.
       MAIN.
           MOVE HIGH-VALUE TO XA.
           DISPLAY "ORD-HV=" FUNCTION ORD(XA).
           MOVE FUNCTION CHAR(20001) TO XA.
           IF XA < HIGH-VALUE DISPLAY "WIDE=LT" ELSE DISPLAY "WIDE=GE"
           END-IF.
           MOVE HIGH-VALUE TO NA.
           IF NA = NX"FFFF" DISPLAY "NAT=FFFF" ELSE DISPLAY "NAT=OTHER"
           END-IF.
           MOVE X"FF" TO XA.
           IF XA = HIGH-VALUE DISPLAY "XFF=HV" ELSE DISPLAY "XFF=NOT-HV"
           END-IF.
           DISPLAY "XFF-ORD=" FUNCTION ORD(XA).
           MOVE FUNCTION CHAR(256) TO XA.
           IF XA = HIGH-VALUE DISPLAY "YU=HV" ELSE DISPLAY "YU=NOT-HV"
           END-IF.
           DISPLAY "YU-ORD=" FUNCTION ORD(XA).
           MOVE HIGH-VALUES TO G.
           DISPLAY "COMP=" GB.
           IF G = HIGH-VALUES DISPLAY "COMP-G=HV"
           ELSE DISPLAY "COMP-G=NOT-HV" END-IF.
           MOVE FUNCTION CHAR(65536) TO XA.
           IF XA IS HVC DISPLAY "CLASS-FFFF=IN"
           ELSE DISPLAY "CLASS-FFFF=OUT" END-IF.
           MOVE FUNCTION CHAR(256) TO XA.
           IF XA IS HVC DISPLAY "CLASS-00FF=IN"
           ELSE DISPLAY "CLASS-00FF=OUT" END-IF.
           OPEN OUTPUT SQ.
           MOVE X"FF" TO SREC.
           MOVE HIGH-VALUE TO SREC(2:1).
           WRITE SREC.
           CLOSE SQ.
           OPEN INPUT SQ.
           READ SQ.
           IF SREC(1:1) = HIGH-VALUE DISPLAY "YUML=HV " FS
           ELSE DISPLAY "YUML=NOT-HV " FS END-IF.
           IF SREC(2:1) = HIGH-VALUE DISPLAY "HV=HV"
           ELSE DISPLAY "HV=NO"
           END-IF.
           CLOSE SQ.
           GOBACK.
       END PROGRAM PB1759HV.
      *>--- test
      *> id: l1c10-quote-bounds-literal
      *> rules: [GR-8.3.3.6.4-8]
      *> portable: unverified
      *>---
      *> ISO §2023:8.3.3.6.4 GR8 — QUOTE shall not bound a literal
      *> "The word QUOTE or QUOTES shall not be used in place of a
      *> quotation symbol to bound a literal."
      *> cite.py --check 8.3.3.6.4 "The word QUOTE or QUOTES shall
      *>   not be used in place of a quotation symbol to bound a
      *>   literal" -> OK  §2023:8.3.3.6.4 GR8  (General rules)
      *> VALUE QUOTE ABC QUOTE would be the literal "ABC" only if
      *> QUOTE could bound a literal. It cannot, so ABC is a bare
      *> word in the literal-1 position of the VALUE clause
      *> (§2023:13.18.63.2), which names no constant: the source is
      *> rejected. The same item with VALUE "ABC" compiles and
      *> DISPLAYs ABC, so this rule is the only reason to reject.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C10N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(5) VALUE QUOTE ABC QUOTE.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY W.
           STOP RUN.
      *>--- test
      *> id: pb3962_figurative_zero_before_a_signed_literal
      *> rules: [SR-8.3.3.3.2-2, GR-8.3.3.6.4-4, SR-8.3.3.6.3-1]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> A FIGURATIVE ZERO FOLLOWED BY A SIGNED NUMERIC LITERAL, IN AN
      *> OPERAND LIST THAT IS NOT AN ARITHMETIC EXPRESSION (kb/Work
      *> PB3962). 8.7.1: the binary arithmetic operators are characters
      *> "preceded by a space and followed by a space"; a sign touching
      *> the digits of the next literal is no binary operator, and
      *> 8.3.3.3.2 2) makes it the literal's own: "If a sign is used, it
      *> shall appear as the leftmost character of the literal". So
      *> ZERO -1 is two operands, the figurative ZERO (the value 0 or
      *> the character '0' depending on context, 8.3.3.6.4 GR4) and the
      *> literal -1. The token rewriter used to read the sign as an
      *> operator, turned the ZERO into an arithmetic zero and left a
      *> list that did not parse (a bare COBOL0001). Each leg fails if
      *> the ZERO is lost or the sign is bound to it:
      *>   ADD ZERO -1 TO X            -> +004  (5 + 0 - 1)
      *>   ADD ZEROS +4 ZERO -2 TO Y GIVING Z
      *>                               -> +002  (0 + 4 + 0 - 2)
      *>   SUBTRACT ZERO -3 FROM X     -> +007  (4 - (0 - 3))
      *>   88 B VALUE ZERO -5, ZERO +2 over Z = 2 -> B TRUE
      *>   88 K VALUE ZERO -1 over V = 0 -> K TRUE (a VALUE list)
      *> ZERO - 1 (the sign's operator spaced) stays the subtraction
      *> 0 - 1 and is not changed by this rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3962A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X    PIC S9(3) VALUE 5.
       01 Y    PIC S9(3) VALUE 0.
       01 Z    PIC S9(3) VALUE 0.
          88 B VALUE ZERO -5, ZERO +2.
       01 V    PIC S9 VALUE 0.
          88 K VALUE ZERO -1.
       01  X-E PIC +999.
       01  Z-E PIC +999.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD ZERO -1 TO X
           MOVE X TO X-E
           DISPLAY X-E
           ADD ZEROS +4 ZERO -2 TO Y GIVING Z
           MOVE Z TO Z-E
           DISPLAY Z-E
           SUBTRACT ZERO -3 FROM X
           MOVE X TO X-E
           DISPLAY X-E
           IF B
               DISPLAY "B TRUE"
           ELSE
               DISPLAY "B FALSE"
           END-IF
           IF K
               DISPLAY "K TRUE"
           ELSE
               DISPLAY "K FALSE"
           END-IF
           COMPUTE X = ZERO - 1
           MOVE X TO X-E
           DISPLAY X-E
           EXIT PROGRAM.
       END PROGRAM PB3962A.
