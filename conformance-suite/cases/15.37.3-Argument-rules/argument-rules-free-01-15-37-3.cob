*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: find_string_argument1_classes
*> rules: [AR-15.37.3-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:15.37.3 AR1 — "Argument-1 shall be a data item or literal of class alphabetic,
      *> alphanumeric, or national." The rule names THREE CLASSES and TWO SPECIES (data item, literal),
      *> and §2023:8.5.2.1 realises each class through more than one kind of item, so this pins the rule's
      *> whole admitted set rather than the one PIC X item every earlier case happens to use.
      *>
      *> §2023:8.5.2.1: "an alphanumeric group item has class and category alphanumeric", and its Table 2
      *> puts categories Alphanumeric, Alphanumeric-edited and "Numeric-edited (if usage is display)"
      *> in class Alphanumeric, and National / National-edited in class National.
      *> §2023:8.4.3.3.4 GR6: "The unique data item has the same class, category, and usage as that defined
      *> for identifier-1" — so a reference-modified alphanumeric item is still class alphanumeric.
      *>
      *> NUMED is Table 2's third class-alphanumeric species, category numeric-edited with usage display —
      *> the one that LOOKS numeric, which is exactly the species a class screen gets wrong. It is written
      *> with a numeric-edited argument-2 because that is a pairing §2023:15.37.3 AR2 admits ("If argument-1 is of
      *> class alphabetic or alphanumeric, argument-2 shall be a data item or literal of either class
      *> alphabetic or alphanumeric" — Table 2 makes BOTH items class alphanumeric). The OTHER pairing r2
      *> equally admits — the same argument-1 beside an alphanumeric LITERAL — is legal source this compiler
      *> REJECTS (COBOL1627). That is a defect of r2's CROSS screen, not of r1's own screen: it belongs to
      *> inventory row AR-15.37.3-2, which today records verdict CONFORMS / state OK, and the repro that
      *> falsifies that reading is repro/find-string-numeric-edited-arg1.cob. r1's admitted set — three
      *> classes × the data-item and literal species, every Table 2 category among them — is complete here.
      *>
      *> Every value below is §2023:15.37.4 RV1's first occurrence (r1 + LAST for NATLAST) over the operand
      *> content named in its comment.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1FSARG1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AA PIC A(9)  VALUE "ABCABCABC".
       01 AX PIC X(9)  VALUE "ABCABCABC".
       01 AE PIC XXBXX VALUE "AB CD".
       01 GRP.
          05 G1 PIC X(4) VALUE "ABCD".
          05 G2 PIC X(4) VALUE "EFGH".
       01 NH PIC N(9) VALUE N"ABCABCABC".
       01 NN PIC N(3) VALUE N"ABC".
       01 EDH PIC ZZZ9.
       01 EDN PIC Z9.
       01 P  PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
      *> Class ALPHABETIC (§2023:8.5.2.2, Table 2 row 1) — "ABCABCABC" holds "BC" at 2, 5, 8; first = 2.
      *> r2 admits the alphanumeric literal argument-2 beside an alphabetic argument-1.
           MOVE FUNCTION FIND-STRING(AA "BC") TO P.
           DISPLAY "ALPHA=" P.
      *> Class ALPHANUMERIC, category alphanumeric — "CA" at 3 and 6; first = 3.
           MOVE FUNCTION FIND-STRING(AX "CA") TO P.
           DISPLAY "ANUM=" P.
      *> Class ALPHANUMERIC as an alphanumeric GROUP item (§2023:8.5.2.1) — the group's characters are
      *> "ABCDEFGH", so "DE" straddles the G1/G2 boundary and starts at 4.
           MOVE FUNCTION FIND-STRING(GRP "DE") TO P.
           DISPLAY "GROUP=" P.
      *> Class ALPHANUMERIC, category ALPHANUMERIC-EDITED (Table 2) — the item holds "AB CD", so the
      *> three characters "B C" start at 2.
           MOVE FUNCTION FIND-STRING(AE "B C") TO P.
           DISPLAY "ANUMEDIT=" P.
      *> Class ALPHANUMERIC, category NUMERIC-EDITED with usage display (Table 2 row Alphanumeric:
      *> "Numeric-edited (if usage is display)"). MOVE 15 leaves EDH's four character positions "  15"
      *> and EDN's two "15", so §2023:15.37.4 RV1's first occurrence of "15" within "  15" is at 3.
           MOVE 15 TO EDH.
           MOVE 15 TO EDN.
           MOVE FUNCTION FIND-STRING(EDH EDN) TO P.
           DISPLAY "NUMED=" P.
      *> Argument-1 as a LITERAL, the species r1 names beside "data item" — "CAB" at 3 and 6; first = 3.
           MOVE FUNCTION FIND-STRING("ABCABCABC" "CAB") TO P.
           DISPLAY "LITALPH=" P.
      *> Class NATIONAL as a data item; r2 then requires a national argument-2. The national character
      *> positions hold "ABCABCABC", so "ABC" is at 1, 4, 7 — first = 1, and LAST (r1) = 7.
           MOVE FUNCTION FIND-STRING(NH NN) TO P.
           DISPLAY "NATITEM=" P.
           MOVE FUNCTION FIND-STRING(NH NN LAST) TO P.
           DISPLAY "NATLAST=" P.
      *> Class NATIONAL as a LITERAL — "BCA" at 2 and 5; first = 2.
           MOVE FUNCTION FIND-STRING(N"ABCABCABC" N"BCA") TO P.
           DISPLAY "LITNAT=" P.
      *> A reference-modified alphanumeric item keeps its class (§2023:8.4.3.3.4 GR6) and is still a data
      *> item — AX(4:6) is "ABCABC", in which "CA" starts at 3.
           MOVE FUNCTION FIND-STRING(AX(4:6) "CA") TO P.
           DISPLAY "REFMOD=" P.
           GOBACK.
       END PROGRAM L1FSARG1.
*>--- test
*> id: pb305-cross-class-national-mixed
*> rules: [AR-15.37.3-2, AR-15.48.3-3, AR-15.59.3-2, AR-15.63.3-2, AR-15.68.3-2, AR-15.71.3-3, AR-15.72.3-3, AR-15.79.3-3, AR-15.87.3-2, AR-15.92.3-2]
*> portable: unverified
*>---
*> kb/Work PB305 - THE OTHER HALF OF THE PROJECTION, so the fix cannot become a blanket acceptance.
*> 8.5.2.1 Table 2 puts category numeric-edited (usage display) in class ALPHANUMERIC, which is what makes
*> FUNCTION FIND-STRING(<PIC ZZ9 item> "5") legal. It does NOT make it class national, and 15.37.3 r2 is
*> two-armed: "If argument-1 is of class alphabetic or alphanumeric, argument-2 shall be a data item or
*> literal of either class alphabetic or alphanumeric. If argument-1 is of class national, argument-2 shall
*> be of class national." A numeric-edited argument-1 lands in the FIRST arm, so a national argument-2 is
*> refused - exactly as a PIC X(3) argument-1 would refuse it.
*> WHY IT IS HERE: the defect PB305 fixed was a screen that SPLIT class alphanumeric in two. The repair is a
*> Table-2 class PROJECTION, and the failure mode of a projection is over-merging - collapsing national into
*> alphanumeric as well and admitting everything. This case is the witness that it did not.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB305NATMIX.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ED PIC ZZ9.
01 NA PIC N(4).
01 P  PIC 9(4).
PROCEDURE DIVISION.
MAIN.
    MOVE 5 TO ED.
    MOVE FUNCTION FIND-STRING(ED NA) TO P.
    STOP RUN.
*>--- test
*> id: pb305-numval-c-edited-category
*> rules: [AR-15.37.3-2, AR-15.48.3-3, AR-15.59.3-2, AR-15.63.3-2, AR-15.68.3-2, AR-15.71.3-3, AR-15.72.3-3, AR-15.79.3-3, AR-15.87.3-2, AR-15.92.3-2]
*> portable: unverified
*>---
*> kb/Work PB305 - THE CLASS PROJECTION MUST NOT LEAK INTO A CATEGORY-WORDED RULE.
*> 15.68.3 is the one function in the catalogue that asks BOTH questions of the same operand: r1 is
*> CATEGORY-worded - "Argument-1 shall be of category alphanumeric or national" - while r2 is CLASS-worded -
*> "Argument-2, if specified, shall be of the same class as argument-1". 8.5.2.1's closing sentence is what
*> keeps them apart: "Use of the name of a data class or data category in the rules of COBOL refers to the
*> category unless class is specifically indicated."
*> So a PIC ZZ9 item, whose CATEGORY is numeric-edited and whose CLASS is alphanumeric, is admitted by r2's
*> class test and REFUSED by r1's category test - and the refusal is the one that must survive. Before
*> PB305 this program was rejected TWICE, once correctly on the category and once on a class disagreement
*> that 8.5.2.1 Table 2 says does not exist; the class complaint is gone and the category one remains.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB305NVCCAT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ED PIC ZZ9.
01 N  PIC 9(4)V99.
PROCEDURE DIVISION.
MAIN.
    MOVE 5 TO ED.
    COMPUTE N = FUNCTION NUMVAL-C(ED "$").
    STOP RUN.
*>--- test
*> id: pb4507-findstr-numeric-function
*> rules: [AR-15.37.3-3]
*> portable: unverified
*>---
      *> PB4507 - ISO §2023:15.37.3 AR3: argument-3 "shall be an integer data item or integer literal". A nested function-identifier
      *> is a data item (§2023:8.4.3.2.4 GR1), but FUNCTION SQRT is a NUMERIC function (§2023:15.2 GR6), not an integer function, so its
      *> temporary item is not an integer data item whatever one reference happens to yield (§2023:8.4.3.2.3 SR11). The refusal is the
      *> §2023:15.3 type 6 integer test now that the operand-shape predicate admits a function-identifier.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGFINDSTRNUMFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X9    PIC X(9) VALUE "ABCABCABC".
       01 T     PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE T = FUNCTION FIND-STRING(X9 "ABC" FUNCTION SQRT(4)).
           STOP RUN.
*>--- test
*> id: pb4507-findstr-parenthesized-function
*> rules: [AR-15.37.3-3]
*> portable: unverified
*>---
      *> PB4507 review R1-1 - ISO §2023:15.37.3 AR3: argument-3 "shall be an integer data item or integer literal". A function-identifier
      *> is a data item (§2023:8.4.3.2.4 GR1), but a PARENTHESIZED function-identifier is an arithmetic expression (§2023:8.8.1.1: "an
      *> arithmetic expression enclosed in parentheses"), and an arithmetic expression is neither. The expression binder drops
      *> the grouping parentheses and binds (FUNCTION ABS(I2)) to the very tree FUNCTION ABS(I2) binds to, so the screen must
      *> take the WRITTEN shape from the binder's statement and not from the tree (PB3678's doctrine).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGFINDSTRPARENFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X9    PIC X(9) VALUE "ABCABCABC".
       01 I2    PIC 9 VALUE 2.
       01 T     PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE T = FUNCTION FIND-STRING(X9 "ABC" (FUNCTION ABS(I2))).
           STOP RUN.
*>--- test
*> id: pb4635-findstr-parenthesized-item
*> rules: [AR-15.37.3-3]
*> portable: unverified
*>---
      *> PB4635 - ISO §2023:15.37.3 AR3: argument-3 "shall be an integer data item or integer literal". (I2) is an arithmetic
      *> expression enclosed in parentheses (§2023:8.8.1.1), not the data item it encloses; the expression binder drops the
      *> grouping parentheses, so the argument binder takes the WRITTEN shape (IntrinsicBinder.BindArgOperandCore).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGFINDSTRPARENITEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X9    PIC X(9) VALUE "ABCABCABC".
       01 I2    PIC 9 VALUE 2.
       01 T     PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE T = FUNCTION FIND-STRING(X9 "ABC" (I2)).
           STOP RUN.
*>--- test
*> id: pb4712-find-string-parenthesized-counter-register
*> rules: [AR-15.37.3-3]
*> portable: unverified
*>---
      *> PB4712 review R1-1 - the counter-register twin of the parenthesized function-identifier refusals. LINAGE-COUNTER written
      *> bare "references a temporary unsigned integer data item" (8.4.3.14.4 r1), so FUNCTION FIND-STRING argument-3 (15.37.3 r3, "an integer data item or integer literal") admits it (pb1153_counter_register_*).
      *> Enclosed in parentheses it is "an arithmetic expression enclosed in parentheses" (8.8.1.1), the same as (I2), which is
      *> refused: the expression binder drops the parentheses, and the argument screens read the bound tree, which is the register's.
      *> Expected: COBOL1627.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGFINDPARENCTR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb4712-counter.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F LINAGE IS 20 LINES.
       01 FR    PIC X(10).
       WORKING-STORAGE SECTION.
       01 I2    PIC S9(4) VALUE -7.
       01 X9    PIC X(9) VALUE "ABC".
       01 N     PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION FIND-STRING(X9 "A" (LINAGE-COUNTER)).
           STOP RUN.
*>--- test
*> id: pb4712_find_string_counter_register_argument
*> rules: [AR-15.37.3-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB4712 review R1-1 - the legal side of pb4712-find-string-parenthesized-counter-register. ISO §2023:15.37.3 AR3: "argument-3
      *> shall be an integer data item or integer literal." LINAGE-COUNTER written bare "references a temporary unsigned integer data
      *> item" (§2023:8.4.3.14.4 GR1), so it is a legal start position; the parenthesized spelling is an arithmetic expression and is
      *> refused. The register is 1 after OPEN OUTPUT (pb1153_counter_register_character_image), and argument-3 "represents the number
      *> of matches to ignore before determining the character position that shall be returned" (§2023:15.37.4 RV2), so one match of "A" in
      *> "AXA" is ignored (position 1) and the function returns the second, position 3. The leg fails if the register stops being a
      *> data item to this argument screen, which now asks the binder's statement that the register was written bare.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4712CTRACCEPT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb4712-counter-accept.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F LINAGE IS 20 LINES.
       01 FR    PIC X(10).
       WORKING-STORAGE SECTION.
       01 X3    PIC X(3) VALUE "AXA".
       01 N     PIC 9(4).
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           COMPUTE N = FUNCTION FIND-STRING(X3 "A" LINAGE-COUNTER)
           DISPLAY "FIND " N
           CLOSE F
           GOBACK.
END PROGRAM PB4712CTRACCEPT.
*>--- test
*> id: pb4635_parenthesized_numeric_arguments
*> rules: [AR-15.37.3-3, AR-15.12.3-1, RV-15.37.4-2]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB4635 - ISO §2023:15.37.3 AR3: "argument-3 shall be an integer data item or integer literal." (cite.py --check 15.37.3
      *> OK), and §2023:15.12.3 AR1 for BASECONVERT's bases. A BARE data item or literal is admitted at those positions; the
      *> same item or literal written in grouping parentheses is "an arithmetic expression enclosed in parentheses"
      *> (§2023:8.8.1.1; §2023:8.8.1.2 GR1: the parenthesized result "is treated" as one operand), which is neither, and is refused
      *> (negative/pb4635-findstr-parenthesized-item, pb4635-baseconvert-parenthesized-literal). In a position that takes
      *> a NUMERIC argument (§2023:15.3, §2023:8.4.3.2.3 SR8: an argument may be "an arithmetic expression") the parentheses change
      *> nothing, so the parenthesized forms below still compile and evaluate.
      *>
      *> EXPECTED VALUES. FIND-STRING (§2023:15.37.4 RV2: argument-3 "represents the number of matches to ignore"): "ABC" occurs
      *> in "ABCABCABC" at 1, 4 and 7, so ignoring I2 = 2 matches (bare item, then bare literal) returns 7. ABS((I2)) = 2,
      *> MOD((7) (I2)) = 7 mod 2 = 1, MAX((I2) (TE(1))) with I2 = 2 and TE(1) = 2 is 2, so the sum is 5. The bare BASECONVERT
      *> of "1A" from base 16 to base 10 is 26 (0x1A).
      *>
      *> THE FUNCTION TYPE SURVIVES THE PARENTHESES (review R1-2). §2023:15.7.1: an Integer argument gives an Integer ABS, and
      *> §2023:15.3 AR6 admits "an arithmetic expression that will always result in an integer value", which (I2) over an
      *> integer item is. So ABS((I2)) is an integer function: FACTORIAL's argument is an integer position that
      *> §2023:8.4.3.2.3 SR11 bars a numeric function from, and FACTORIAL(2) = 2 (0002 in T); and the count of PERFORM ... TIMES
      *> is MAX((I2) 1) = 2, so CNT reaches 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4635PARENNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X9   PIC X(9) VALUE "ABCABCABC".
       01 I2   PIC 9 VALUE 2.
       01 B16  PIC 99 VALUE 16.
       01 TB.
          05 TE PIC 9 OCCURS 3 VALUE 2.
       01 T    PIC 9(4).
       01 CNT  PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE T = FUNCTION FIND-STRING(X9 "ABC" I2)
           DISPLAY "ITEM=" T
           COMPUTE T = FUNCTION FIND-STRING(X9 "ABC" 2)
           DISPLAY "LITERAL=" T
           COMPUTE T = FUNCTION ABS((I2)) + FUNCTION MOD((7) (I2))
               + FUNCTION MAX((I2) (TE(1)))
           DISPLAY "NUMERIC=" T
           DISPLAY "BASES=" FUNCTION BASECONVERT("1A" B16 10)
           COMPUTE T = FUNCTION FACTORIAL(FUNCTION ABS((I2)))
           DISPLAY "INTTYPE=" T
           PERFORM FUNCTION MAX((I2) 1) TIMES
               ADD 1 TO CNT
           END-PERFORM
           DISPLAY "TIMES=" CNT
           GOBACK.
       END PROGRAM PB4635PARENNUM.
*>--- test
*> id: pb4507_find_string_function_argument_3
*> rules: [AR-15.37.3-3, RV-15.37.4-2]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB4507 - ISO §2023:15.37.3 AR3: "argument-3 shall be an integer data item or integer literal." (cite.py --check
      *> 15.37.3 OK). §2023:8.4.3.2.4 GR1: "A function-identifier references a temporary data item whose value is determined
      *> when the function is referenced at runtime." An INTEGER function (§2023:15.2 GR5: "An integer function has an
      *> operational sign and no digits to the right of the decimal point") therefore returns an integer data item, and
      *> argument-3 may be one. The screen used to bar every nested function; an arithmetic expression stays barred
      *> (negative/pb58-findstr-expr), and so does a numeric function that is not an integer function, by the §2023:15.3
      *> type 6 integer test (negative/pb4507-findstr-numeric-function).
      *>
      *> EXPECTED VALUES, from §2023:15.37.4 RV2 - "argument-3 represents the number of matches to ignore before determining the
      *> character position that shall be returned": "ABC" occurs in "ABCABCABC" at positions 1, 4 and 7, so ignoring 1
      *> match returns 4, ignoring 2 returns 7, and ignoring 3 (no match left, r3) returns 0. FUNCTION LENGTH of the
      *> variable-length group VG (an integer function, §2023:15.50.1) is the integer 2 with NV = 2, so it ignores 2 matches
      *> and returns 7 (review R1-1: the binder lowers it to a sum, but it is still a function-identifier).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4507FINDSTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X9   PIC X(9) VALUE "ABCABCABC".
       01 I2   PIC 9 VALUE 2.
       01 NV   PIC 9 VALUE 2.
       01 VG.
          05 VE PIC X OCCURS 1 TO 9 DEPENDING ON NV.
       01 T    PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE T = FUNCTION FIND-STRING(X9 "ABC" FUNCTION INTEGER(1))
           DISPLAY "INTEGER1=" T
           COMPUTE T = FUNCTION FIND-STRING(X9 "ABC" FUNCTION ABS(I2))
           DISPLAY "ABSITEM=" T
           COMPUTE T = FUNCTION FIND-STRING(X9 "ABC" FUNCTION INTEGER(3))
           DISPLAY "NOMATCH=" T
           COMPUTE T = FUNCTION FIND-STRING(X9 "ABC" FUNCTION LENGTH(VG))
           DISPLAY "LENGTHVG=" T
           GOBACK.
       END PROGRAM PB4507FINDSTR.
