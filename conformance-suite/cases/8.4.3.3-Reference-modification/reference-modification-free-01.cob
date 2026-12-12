*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb6304_inline_invocation_ref_mod_in_range
*> rules: [GR-8.4.3.1.4-1, SR-8.4.3.3.3-3, GR-8.4.3.3.4-5]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB6304 - a reference-modified inline method invocation obeys the rules a reference-modified data
      *> item obeys; this is the legal edge of them, the control of the two refusals beside it
      *> (pb6304-inline-invocation-ref-mod-twice, pb6304-inline-invocation-ref-mod-out-of-range).
      *> 8.4.3.1.4 GR1g: a reference modifier applies to the identifier on its left, here the invocation, whose value
      *> is the 8.4.3.4.4 GR1c temporary with the description of GETNAME's RETURNING item, PIC X(8). 8.4.3.3.3 SR3:
      *> "Identifier-1 shall not be a reference-modification format identifier." (cite.py OK) - one modifier is
      *> legal. 8.4.3.3.4 GR5b: leftmost-position names a position of the item (1 to 8), GR5c: "The sum of
      *> leftmost-position and length minus the value one shall be less than or equal to the number of positions in
      *> the data item referenced by identifier-1" (cite.py OK).
      *> Expected values, DERIVED: GETNAME returns "ACCOUNT" in PIC X(8), so the item is ACCOUNT and a space.
      *>   A  (1:3)  positions 1 to 3, the first position                        -> ACC
      *>   B  (6:3)  positions 6 to 8, the last position is the 8th (6 + 3 - 1)  -> "NT" and a space
      *>   C  (8:1)  the last position alone                                     -> a space
      *> WHY EACH LEG FAILS. A screen that counted the item as 7 positions (the literal's length) refuses B and C;
      *> one that refuses a start equal to the size refuses C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6304LEGAL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB6304ACC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 USAGE OBJECT REFERENCE PB6304ACC.
       01 W3 PIC X(3).
       01 W1 PIC X.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB6304ACC "NEW" RETURNING A1.
           MOVE A1 :: "GETNAME" (1:3) TO W3.
           DISPLAY "A=" W3 "|".
           MOVE A1 :: "GETNAME" (6:3) TO W3.
           DISPLAY "B=" W3 "|".
           MOVE A1 :: "GETNAME" (8:1) TO W1.
           DISPLAY "C=" W1 "|".
           GOBACK.
       END PROGRAM PB6304LEGAL.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB6304ACC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GETNAME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-NAME PIC X(8).
       PROCEDURE DIVISION RETURNING LK-NAME.
       MAIN.
           MOVE "ACCOUNT" TO LK-NAME.
       END METHOD GETNAME.
       END OBJECT.
       END CLASS PB6304ACC.
*>--- test
*> id: pb73_table16_function_type_and_boolean_view
*> rules: [GR-8.4.3.3.4-1, GR-8.4.3.3.4-2, GR-8.4.3.3.4-6, SR-14.9.25.3-10, GR-15.2-1, GR-15.2-4, GR-15.2-5, DOC-A.1-92]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> PB73 - two Table-16 (ISO 14.9.25.3 SR10) derivations, adjudicated 2026-08-18.
      *>
      *> (1) A function's 15.2 TYPE decides its Table-16 row as a MOVE sender. An INTEGER function ("an operational
      *>     sign and no digits to the right of the decimal point", 15.2 item 5) is the Integer row - alphanumeric and
      *>     national receivers are legal (the item-92 text form: the significant digits, no padding). A NUMERIC
      *>     function (item 4 - "an operational sign", nothing said about the decimal point) is the Noninteger row:
      *>     legal only into a numeric or numeric-edited receiver - 8.4.3.2.3 SR11 states the same principle for the
      *>     integer-operand positions ("a numeric function shall not be specified where an integer operand is
      *>     required, even though a particular reference of the numeric function might yield an integer value").
      *>     The negatives pb73-move-numeric-function-to-* pin the refusal; --permissive keeps the former admission
      *>     as its literal text, with a warning.
      *> (2) 8.4.3.3.4 GR2 ("operated upon for purposes of reference modification as if it were redefined as a
      *>     data item of class and category alphanumeric") governs the OPERATION - the positions - and GR6 the
      *>     RESULT: "the same class, category, and usage as that defined for identifier-1" except an EXHAUSTIVE
      *>     list (edited -> un-edited, numeric -> alphanumeric/national) that names neither boolean nor
      *>     alphabetic. So a DISPLAY-FORM boolean's slice is BOOLEAN (GR1 gives a boolean item boolean positions
      *>     in either form; GR5a makes them character positions unless the usage is bit) exactly as a BIT-form
      *>     one's is: it moves to boolean and alphanumeric receivers, is a class-boolean argument, and is refused
      *>     into PIC 9 (the negatives pb73-move-display-boolean-view-to-numeric / -bit-boolean-view-to-numeric).
      *>     The same reading keeps an ALPHABETIC slice alphabetic - PB72's 2026-08-09 erasure is reversed
      *>     (negatives pb73-move-alphabetic-view-to-boolean / -to-numeric).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB73T16.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X10  PIC X(10).
       01 N9   PIC 9.
       01 NUM  PIC 9(3)V99 VALUE 12.5.
       01 B4   PIC 1(4) VALUE B"1010".
       01 BB4  PIC 1(4) USAGE BIT VALUE B"1010".
       01 BB2  PIC 1(2) USAGE BIT.
       PROCEDURE DIVISION.
      *> integer-typed functions: Table 16's Integer row admits an alphanumeric receiver
           MOVE FUNCTION ORD("A") TO X10
           DISPLAY "ORD=[" X10 "]"
           MOVE FUNCTION LENGTH(X10) TO X10
           DISPLAY "LEN=[" X10 "]"
           MOVE FUNCTION MAX(3 -14 8) TO X10
           DISPLAY "MAX=[" X10 "]"
           MOVE FUNCTION ABS(-7) TO X10
           DISPLAY "ABS=[" X10 "]"
           MOVE FUNCTION INTEGER-PART(NUM) TO X10
           DISPLAY "IPT=[" X10 "]"
      *> numeric-typed functions: the Noninteger row still admits a NUMERIC receiver
           MOVE FUNCTION SQRT(16) TO N9
           DISPLAY "SQRT=" N9
           MOVE FUNCTION NUMVAL("7.9") TO N9
           DISPLAY "NUMVAL=" N9
      *> a display-form boolean's ref-mod view is BOOLEAN (GR6 base): boolean and alphanumeric receivers, a
      *> class-boolean argument (15.45.3 r1), and an alphanumeric sender into it (Alphanumeric -> Boolean: Yes)
           MOVE B4(3:2) TO X10
           DISPLAY "B4(3:2)->X=[" X10 "]"
           MOVE B4(3:2) TO BB2
           DISPLAY "B4(3:2)->BB2=" BB2
           COMPUTE N9 = FUNCTION INTEGER-OF-BOOLEAN(B4(2:3))
           DISPLAY "IOB(B4(2:3))=" N9
           MOVE "11" TO B4(2:2)
           DISPLAY "B4=" B4
      *> a BIT-form boolean's view is boolean over BIT positions (GR1 / GR5a): the same cells
           MOVE BB4(2:2) TO BB2
           DISPLAY "BB4(2:2)->BB2=" BB2
           COMPUTE N9 = FUNCTION INTEGER-OF-BOOLEAN(BB4(1:3))
           DISPLAY "IOB(BB4(1:3))=" N9
           GOBACK.
END PROGRAM PB73T16.
*>--- test
*> id: pb73-move-display-boolean-view-to-numeric
*> rules: [GR-8.4.3.3.4-1, GR-8.4.3.3.4-6, SR-14.9.25.3-10]
*> portable: unverified
*>---
      *> ISO 8.4.3.3.4 GR6: a reference-modified DISPLAY-form boolean item (PIC 1 without USAGE BIT) is a BOOLEAN
      *> unique data item - GR6's exception list (edited, numeric) is exhaustive and GR2's "as if redefined as
      *> alphanumeric" governs the operation's positions, not the result's category (kb/Work PB73, adjudicated
      *> 2026-08-18) - and Table 16 makes Boolean -> Numeric "No". The BIT-form twin is the same cell
      *> (pb73-move-bit-boolean-view-to-numeric); the legal cells are golden pb73_table16_function_type_and_boolean_view.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB73DBN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B4  PIC 1(4) VALUE B"1010".
       01 N9  PIC 9.
       PROCEDURE DIVISION.
           MOVE B4(1:1) TO N9.
           STOP RUN.
*>--- test
*> id: pb73-move-bit-boolean-view-to-numeric
*> rules: [GR-8.4.3.3.4-1, SR-14.9.25.3-10]
*> portable: unverified
*>---
      *> ISO 8.4.3.3.4 GR1/GR5a/GR6: a reference-modified USAGE BIT boolean item is a boolean unique data item (bit
      *> positions; "the same class, category, and usage" - GR2's alphanumeric redefinition applies only to a
      *> usage-DISPLAY item), and Table 16 makes Boolean -> Numeric "No". The display-form twin (PIC 1 without
      *> USAGE BIT) IS alphanumeric under GR2 and moves legally - golden pb73_table16_function_type_and_boolean_view.
      *> kb/Work PB73.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB73BBN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BB4 PIC 1(4) USAGE BIT VALUE B"1010".
       01 N9  PIC 9.
       PROCEDURE DIVISION.
           MOVE BB4(1:1) TO N9.
           STOP RUN.
*>--- test
*> id: pb73-move-alphabetic-view-to-boolean
*> rules: [GR-8.4.3.3.4-2, GR-8.4.3.3.4-6, SR-14.9.25.3-10]
*> portable: unverified
*>---
      *> ISO 8.4.3.3.4 GR6: a reference-modified ALPHABETIC item keeps class and category alphabetic (the exception
      *> list names alphanumeric-edited, national-edited, numeric and numeric-edited - not alphabetic; GR2's
      *> alphanumeric redefinition governs the ref-mod OPERATION), so Table 16's Alphabetic -> Boolean "No" refuses
      *> it exactly as it refuses the unsliced item. This cell was pinned ADMITTED by golden pb72_table16_admitted_cells
      *> (RA) from 2026-08-09 to 2026-08-18; kb/Work PB73 re-adjudicated it. --permissive keeps the GnuCOBOL reading
      *> (any slice is alphanumeric) with a warning.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB73AVB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A  PIC A(4)  VALUE "ABCD".
       01 WS-B  PIC 1(2).
       PROCEDURE DIVISION.
           MOVE WS-A(1:2) TO WS-B.
           STOP RUN.
*>--- test
*> id: pb72_table16_admitted_cells
*> rules: [GR-8.4.3.3.4-2, GR-8.4.3.3.4-6, SR-14.9.25.3-10, AR-15.3-1, RV-15.18.4-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 14.9.25.3 SR10, Table 16 - the ADMITTED cells the PB72/PB59-7 landing must not lose, each the
      *> "Yes" twin of a newly refused "No" cell:
      *> RB: a REF-MOD view is plain class-and-category ALPHANUMERIC (8.4.3.3.4 GR2/GR6 - never the inner
      *>     item's alphabetic/edited row), so an edited item's slice moves to a BOOLEAN receiver - the
      *>     alphanumeric-to-boolean "Yes" cell. Before the fix the inner item's flags rode the view and this
      *>     legal MOVE was refused 0819.
      *> (RA - an ALPHABETIC item's slice into a boolean receiver - was pinned here as admitted from 2026-08-09 to
      *>     2026-08-18; kb/Work PB73 re-adjudicated it: 8.4.3.3.4 GR6's exception list is exhaustive and does
      *>     not name alphabetic, so the view stays ALPHABETIC and Alphabetic -> Boolean is Table 16's "No" - now
      *>     the negative pb73-move-alphabetic-view-to-boolean; --permissive keeps the erasure with a warning.)
      *> XB: FUNCTION CONCAT over plain PIC X arguments is 15.18.4 r3's "otherwise" arm - ALPHANUMERIC -
      *>     and moves to a boolean receiver (the discriminating twin of the rejected all-PIC-A form,
      *>     negative pb59-concat-alphabetic-to-boolean).
      *> MX: a MIXED alphabetic+alphanumeric argument list is likewise the "otherwise" arm - r3 demands
      *>     argument-1 AND all argument-2 be class alphabetic for the alphabetic result.
      *> THE VALUES: RB and XB move only the characters '0' and '1', so each lands as that boolean value. MX moves
      *>     "AB01", and 14.6.8.6 transfers it "after any necessary conversion, into the corresponding boolean
      *>     positions"; no rule converts a character that is not a boolean one, so determination D-B5
      *>     (docs/CONFORMANCE.md; kb/Work PB3666) does: '1' is boolean one and every other character (here A and B)
      *>     boolean zero, giving 0001.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB72ADMIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-AE PIC XXBXX VALUE "01 01".
       01 WS-A  PIC A(4)  VALUE "ABCD".
       01 WS-A1 PIC A(2)  VALUE "AB".
       01 WS-X1 PIC X(2)  VALUE "01".
       01 WS-B  PIC 1(2).
       01 WS-B4 PIC 1(4).
       PROCEDURE DIVISION.
           MOVE WS-AE(1:2) TO WS-B
           DISPLAY "RB=" WS-B
           MOVE FUNCTION CONCAT(WS-X1 WS-X1) TO WS-B4
           DISPLAY "XB=" WS-B4
           MOVE FUNCTION CONCAT(WS-A1 WS-X1) TO WS-B4
           DISPLAY "MX=" WS-B4
           GOBACK.
       END PROGRAM PB72ADMIT.
*>--- test
*> id: pb646_national_form_numeric_2002
*> rules: [GR-8.4.3.3.4-3, GR-13.18.40.4-1, GR-13.18.40.4-8, GR-13.18.49.4-3, GR-13.18.49.4-5, SR-13.18.60.3-12, SR-13.18.63.3-8]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB646 - the NATIONAL-FORM data of ISO 1989:2023 13.18.60.3 SR12: a numeric, a
      *> numeric-edited and a boolean PICTURE under USAGE NATIONAL.
      *>
      *> 13.18.60.3 SR12: "An elementary data item with usage national shall be described with a
      *> picture character-string that describes a boolean, national, national-edited, numeric, or
      *> numeric-edited data item." FIVE shapes; the first two of them (national, national-edited) were
      *> already live and the other three were refused BY NAME at COBOL0899 until this landing.
      *>
      *> WHAT USAGE NATIONAL CHANGES, AND WHAT IT DOES NOT.
      *>   13.18.40.4 GR1: "When the usage of the subject of the entry is national, each symbol
      *>     representing a character position defines a national character position." So the item's
      *>     digits, its separate sign and its insertion characters are NATIONAL character positions -
      *>     the same characters its DISPLAY twin holds, in a different character set.
      *>   13.18.60.4 GR8: "National characters shall be represented in the storage of the computer as
      *>     characters of a uniform size equal to or a multiple of the size of characters in the
      *>     computer's alphanumeric character set." The implementor pins that size; WiseOwl COBOL pins TWO
      *>     bytes, UTF-16BE (data-model design D-N1), so an n-position item occupies 2n bytes.
      *> Nothing else moves: the VALUE is the same number, the arithmetic is the same arithmetic, and
      *> the character image is the same digit run (design D-N7).
      *>
      *> EVERY expected line below is computed from the standard, not read off a run:
      *>
      *> NNUM  PIC 9(3) USAGE NATIONAL VALUE 123 -> three '9' digit positions (GR14: "Each symbol '9'
      *>       represents a digit position that contains a numeral and is counted in the size of the
      *>       item"), so [123]; after ADD 1, [124]. FUNCTION LENGTH is 15.50.4 r2 - "an elementary
      *>       data item of usage national other than a boolean data item ... the length of argument-1
      *>       in national character positions" - so 3; FUNCTION BYTE-LENGTH is GR8's size, 2 x 3 = 6.
      *>
      *> NSGN  PIC S9(3) USAGE NATIONAL SIGN IS LEADING SEPARATE VALUE -45. 13.18.52.3 SR2 admits the
      *>       SIGN clause here by name ("The usage of an elementary item for which the SIGN clause is
      *>       specified shall be display or national") and GR6a makes the separate sign "the leading
      *>       (or, respectively, trailing) character position of the data item to which it applies;
      *>       this character position is not a digit position", with GR6b's operational signs '+' and
      *>       '-'. So the item is FOUR national character positions - [-045] - LENGTH 4 and
      *>       BYTE-LENGTH 8. (Its DISPLAY twin answers 4 for LENGTH too; the two spellings differ only
      *>       in GR8's per-character size.)
      *>
      *> GSE / SAMES  13.18.49.4 GR5: "If an alphanumeric group item, national group item, or
      *>       strongly-typed group item to which data-name-1 is subordinate contains a SIGN clause,
      *>       the effect is as though that SIGN clause had been specified for the subject of the
      *>       entry." GR3 says the same for a USAGE clause and GR1 copies the rest of the
      *>       description ("the effect ... is as though the data description identified by
      *>       data-name-1 had been coded in place of the SAME AS clause, excluding the level-number,
      *>       name, and the CONSTANT RECORD, EXTERNAL, GLOBAL, REDEFINES, and SELECT WHEN clauses" -
      *>       the VALUE clause is not in that list, so it comes too). SAMES therefore IS GSE's
      *>       description: usage national, PIC S9(3), SIGN IS LEADING SEPARATE, VALUE -45 - and by
      *>       13.18.52.4 GR6a over 13.18.40.4 GR1 that is FOUR national character positions,
      *>       [-045], LENGTH 4, BYTE-LENGTH 8 - the same three answers GSE itself gives. The two
      *>       routes by which an item acquires an ancestor's SIGN clause must agree; while they did
      *>       not, this shape measured 3 / 6 / [04N] (the over-punch image of a DISPLAY item).
      *>
      *> NED   PIC ZZ9 USAGE NATIONAL VALUE N"  7". 8.5.2.1 Table 2 puts "Numeric-edited (if usage is
      *>       national)" in class NATIONAL, so 13.18.63.3 SR7 - "If the item is of category
      *>       numeric-edited and the literal is of class alphanumeric or national, the class of the
      *>       literal shall conform to that of the data item" - requires a NATIONAL literal here, and
      *>       SR11 does not edit it ("Editing characters ... are used in editing of the initial value
      *>       when the data item is initialized and the literal is numeric"), so it stores verbatim:
      *>       [  7]. After MOVE 42, GR14's Z ("represents a ... digit position ... leading zeroes are
      *>       replaced by the space character") suppresses the one leading zero of 042: [ 42].
      *>       MOVE NED TO D3 then DE-EDITS (14.9.25.4 GR5 - "De-editing takes place only when the
      *>       sending operand is a numeric-edited data item and the receiving item is a numeric or a
      *>       numeric-edited data item"): [042].
      *>
      *> NBOOL PIC 1(4) USAGE NATIONAL VALUE B"1010". 13.18.40.4 GR8 ("To define an item as boolean,
      *>       character-string-1 shall contain only one or more occurrences of the symbol '1'") makes
      *>       it category boolean, SR12 admits the usage, and 13.18.63.3 SR10 takes the boolean
      *>       literal: [1010]. FUNCTION LENGTH is 15.50.4 r1, "the length of argument-1 in boolean
      *>       positions" - 4 - while BYTE-LENGTH is GR8's size over those 4 national positions, 8.
      *>
      *> NBZ / NBZN  13.18.8.3 SR2 admits BLANK WHEN ZERO on a usage-NATIONAL item by name ("The
      *>       subject of the entry shall be implicitly or explicitly described as usage display or
      *>       usage national"). 13.18.63.3 SR8: "When a numeric-edited data description includes the
      *>       BLANK WHEN ZERO clause and the VALUE clause uses either an alphanumeric or national
      *>       literal, the BLANK WHEN ZERO clause has no effect on initialization" - so NBZ, seeded
      *>       from N"  0", keeps [  0]; NBZN, STORED from the NUMERIC literal 0 by a MOVE (a numeric literal VALUE on a
      *>       numeric-edited item is a COBOL-2023 permission, Annex E.3.3 item 43), is blanked by
      *>       13.18.8.4 GR1 alone (a receiving operand set to zero; no VALUE clause is involved): [   ]. After MOVE 0 the clause applies to both: [   ] / [   ].
      *>
      *> GL    13.18.60.4 GR1 - "If the USAGE clause is specified or implied at a group level, it
      *>       applies only to each elementary item in the group" - so GL is the SAME item its written
      *>       spelling produces: [012].
      *>
      *> NGA / NGB  A GROUP-LEVEL VALUE over a NATIONAL GROUP, which is the one group shape whose
      *>       subordinate numeric items may be national at all. 13.18.29.3 SR3: "All elementary items
      *>       subordinate to the subject of the entry shall be explicitly or implicitly described as
      *>       usage national" - and the rule contemplates numeric ones by name ("Any signed numeric
      *>       data items shall be described with the SIGN IS SEPARATE clause"). 13.18.63.3 SR14's
      *>       usage-DISPLAY requirement is written about items "subordinate to an alphanumeric group
      *>       item" and so does not reach here; SR5 requires the group VALUE literal to be a NATIONAL
      *>       literal, and 13.18.63.4 GR5 - "If a VALUE clause is specified in a data description
      *>       entry of a group item, the group area is initialized without consideration for the
      *>       individual elementary or group items contained within this group" - deposits it
      *>       POSITIONALLY. 13.18.29.4 GR2b measures that area as "PICTURE N(m), where m is the
      *>       length of the group": NGA's 2 national positions + NGB's 3 = 5, so N"AB123" fills it
      *>       exactly and the members take positions 1-2 and 3-5: [AB] and [123]. That is the same
      *>       distribution the ALPHANUMERIC twin AGA/AGB gets from "AB123" - the national form
      *>       differs only in 13.18.60.4 GR8's per-character size (design D-N7), never in which
      *>       characters land where.
      *>
      *> NNUM(2:2)  8.4.3.3.4 GR3: "If the data item referenced by identifier-1 is explicitly or
      *>       implicitly described as usage NATIONAL and its category is other than national, it is
      *>       operated upon for purposes of reference modification as if it were redefined as a data
      *>       item of class and category national of the same size", and GR6c makes the slice class
      *>       and category NATIONAL. Over [124] the slice is positions 2-3: [24]. Table 16's National
      *>       row then admits the national receiver.
      *>
      *> NUMERIC class condition: 8.8.4.4.4 - "If the usage of the data item referenced by identifier-1
      *>       is implicitly or explicitly display or national, the condition is true if the presence or
      *>       absence of an operational sign ... is in agreement with the data description ... and if
      *>       the content, except for the operational sign, consists entirely of the characters 0, 1,
      *>       2, 3, ..., 9" - true for both NNUM and NSGN.
      *>
      *> The BYTE image is pinned by conformance:cases/13.18.40-PICTURE/pb646_national_form_numeric_bytes (a REDEFINES
      *> over the same items) and the 85 rejection by
      *> conformance:cases/13.18.40-PICTURE/pb646-national-form-numeric-at-85 (COBOL0900).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB646NF2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NNUM  PIC 9(3) USAGE NATIONAL VALUE 123.
       01 NSGN  PIC S9(3) USAGE NATIONAL SIGN IS LEADING SEPARATE VALUE -45.
       01 NED   PIC ZZ9 USAGE NATIONAL VALUE N"  7".
       01 NBOOL PIC 1(4) USAGE NATIONAL VALUE B"1010".
       01 NBZ   PIC ZZ9 USAGE NATIONAL BLANK WHEN ZERO VALUE N"  0".
       01 NBZN  PIC ZZ9 USAGE NATIONAL BLANK WHEN ZERO.
       01 GRP   USAGE NATIONAL.
          05 GL PIC 9(3) VALUE 12.
       01 GSGN  USAGE NATIONAL SIGN IS LEADING SEPARATE.
          05 GSE PIC S9(3) VALUE -45.
       01 SAMES SAME AS GSE.
       01 NG GROUP-USAGE NATIONAL VALUE N"AB123".
          05 NGA PIC N(2).
          05 NGB PIC 9(3).
       01 AG VALUE "AB123".
          05 AGA PIC X(2).
          05 AGB PIC 9(3).
       01 D3    PIC 9(3) VALUE 0.
       01 NW    PIC N(2).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "NNUM=[" NNUM "]"
           DISPLAY "NSGN=[" NSGN "]"
           DISPLAY "NED=[" NED "]"
           DISPLAY "NBOOL=[" NBOOL "]"
           DISPLAY "NBZ=[" NBZ "]"
           MOVE 0 TO NBZN
           DISPLAY "NBZN=[" NBZN "]"
           DISPLAY "GL=[" GL "]"
      *> 13.18.49.4 GR1/GR3/GR5 - the SAME AS subject is the target's whole description, ancestor
      *> USAGE and SIGN clauses included.
           DISPLAY "GSE=[" GSE "]"
           DISPLAY "SAMES=[" SAMES "]"
           DISPLAY "SLEN=" FUNCTION LENGTH(SAMES) " "
               FUNCTION BYTE-LENGTH(SAMES)
      *> 13.18.63.4 GR5 over a national group - the positional deposit, against its alphanumeric twin.
           DISPLAY "NG=[" NGA "][" NGB "]"
           DISPLAY "AG=[" AGA "][" AGB "]"
      *> The value is the number, not the characters: arithmetic is the DISPLAY twin's arithmetic.
           ADD 1 TO NNUM
           DISPLAY "ADD=[" NNUM "]"
           MOVE 42 TO NED
           DISPLAY "EDIT=[" NED "]"
           MOVE NED TO D3
           DISPLAY "DEEDIT=[" D3 "]"
      *> 13.18.8.4 GR1 - a zero STORED into either blank-when-zero item blanks it.
           MOVE 0 TO NBZ
           MOVE 0 TO NBZN
           DISPLAY "BZ0=[" NBZ "][" NBZN "]"
      *> 15.50.4 r1 / r2 and 13.18.60.4 GR8.
           DISPLAY "LEN=" FUNCTION LENGTH(NNUM) " " FUNCTION LENGTH(NSGN)
               " " FUNCTION LENGTH(NBOOL)
           DISPLAY "BYTES=" FUNCTION BYTE-LENGTH(NNUM) " "
               FUNCTION BYTE-LENGTH(NSGN) " " FUNCTION BYTE-LENGTH(NBOOL)
      *> 8.8.4.4.4 - the NUMERIC class condition over a usage-national numeric item.
           IF NNUM IS NUMERIC THEN DISPLAY "NUM1=YES" ELSE DISPLAY "NUM1=NO"
           END-IF
           IF NSGN IS NUMERIC THEN DISPLAY "NUM2=YES" ELSE DISPLAY "NUM2=NO"
           END-IF
      *> 8.4.3.3.4 GR3/GR6c - the slice is class and category national.
           MOVE NNUM(2:2) TO NW
           DISPLAY "REFMOD=[" NW "]"
           GOBACK.
END PROGRAM PB646NF2.
*>--- test
*> id: pb546_national_leaf_one_width
*> rules: [GR-8.4.3.3.4-3, GR-13.18.60.4-8, SR-14.8.2.2-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB546 - ONE unit reader: how many bytes a position occupies is a
      *> function of the USAGE (ISO 13.18.60.4 GR8; design D-N1: two bytes, UTF-16),
      *> so every category a usage-national item can have (13.18.60.3 SR12: boolean,
      *> national, national-edited, numeric, numeric-edited) occupies two bytes a
      *> position, whole or reference-modified (8.4.3.3.4 GR3: the slice is operated
      *> upon as if national of the same size). BYTE-LENGTH is bytes (15.14.4 r1);
      *> LENGTH of a boolean item counts boolean positions (15.50.4 r1); an
      *> alphanumeric group counts a national position as the two bytes it
      *> occupies (15.50.4 r3), so A sits at bytes 5-6 of G.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB546P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BN  PIC 1(4) USAGE NATIONAL VALUE B"1010".
       01 NN  PIC 9(4) USAGE NATIONAL VALUE 1234.
       01 NED PIC ZZ9 USAGE NATIONAL.
       01 NE  PIC NBN VALUE N"AB".
       01 G.
          05 N PIC N(2) USAGE NATIONAL.
          05 A PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           MOVE N"AB" TO N
           MOVE "YZ" TO A
           DISPLAY "BYTE-LENGTH-BN=" FUNCTION BYTE-LENGTH(BN)
           DISPLAY "BYTE-LENGTH-BN-1-2=" FUNCTION BYTE-LENGTH(BN(1:2))
           DISPLAY "LENGTH-BN-1-2=" FUNCTION LENGTH(BN(1:2))
           DISPLAY "BYTE-LENGTH-NN=" FUNCTION BYTE-LENGTH(NN)
           DISPLAY "BYTE-LENGTH-NN-1-2=" FUNCTION BYTE-LENGTH(NN(1:2))
           DISPLAY "BYTE-LENGTH-NED=" FUNCTION BYTE-LENGTH(NED)
           DISPLAY "BYTE-LENGTH-NED-1-2=" FUNCTION BYTE-LENGTH(NED(1:2))
           DISPLAY "BYTE-LENGTH-NE=" FUNCTION BYTE-LENGTH(NE)
           DISPLAY "BYTE-LENGTH-NE-1-2=" FUNCTION BYTE-LENGTH(NE(1:2))
           DISPLAY "LENGTH-G=" FUNCTION LENGTH(G)
           DISPLAY "BYTE-LENGTH-G=" FUNCTION BYTE-LENGTH(G)
           DISPLAY "A-AT-5-6=[" G(5:2) "]"
           GOBACK.
END PROGRAM PB546P.
*>--- test
*> id: ec_bound_ref_mod
*> rules: [GR-8.4.3.3.4-4, GR-8.4.3.3.4-5]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> EC-BOUND-REF-MOD (ISO §2023:8.4.3.3.4, spec :7089; Table 13 Fatal): a reference
      *> modification whose leftmost-position or length is out of range — here
      *> WS-X(7:2) on a 5-position item, leftmost 7 > 5 — raises the fatal
      *> EC-BOUND-REF-MOD during the MOVE's source evaluation (before the store, so
      *> WS-Y is unchanged). Under >>TURN EC-BOUND-REF-MOD CHECKING ON the USE AFTER
      *> EXCEPTION CONDITION declarative selects (§2023:14.9.49), reports the condition via
      *> FUNCTION EXCEPTION-STATUS (§2023:15.33), and RESUME AT NEXT STATEMENT (§2023:14.9.33)
      *> continues past the aborted MOVE. With checking OFF the out-of-range ref-mod
      *> clamps/space-pads (the lenient default), so this is a checking-ON observable.
      >>TURN EC-BOUND-REF-MOD CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EC-BOUND-RM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(5) VALUE "HELLO".
       01 WS-Y PIC X(2) VALUE "??".
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-REF-MOD.
       H-P.
           DISPLAY "CAUGHT=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE WS-X (7:2) TO WS-Y.
           DISPLAY "Y=[" WS-Y "]".
           STOP RUN.
*>--- test
*> id: pb6298_turn_checking_refused_at_85
*> rules: [GR-8.4.3.3.4-5]
*> portable: unverified
*>---
      *> kb/Work PB6298 - the below-edition refusal of pb6298_unchecked_abort_raises_no_condition:
      *> exception conditions and the >>TURN directive that enables checking for one begin at
      *> COBOL-2002 (cite.py: OK §2002:7.2.19 "The TURN directive is used to turn checking for
      *> specified exception conditions on or off"; COBOL-85 has no exception conditions), so at 85 there is
      *> no checking to enable and the program is refused. At 85 the reference-modification
      *> violation of that test is an undefined result with no condition (§1985:IV.4.3.8.4.4 GR4).
       >>TURN EC-BOUND-REF-MOD CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6298TURN85.
       PROCEDURE DIVISION.
           DISPLAY "NEVER COMPILED"
           STOP RUN.
*>--- test
*> id: pb6298_unchecked_abort_raises_no_condition
*> rules: [GR-8.4.3.3.4-5]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB6298 - a violation whose checking is NOT enabled raises no exception condition,
      *> so an ENCLOSING or ACTIVATING element that has checking enabled never sees one.
      *>   cite.py: OK 14.6.13.1.1 "If no exception is detected during the execution of a statement
      *>   or if checking for an exception that occurs is not enabled, no exception condition is
      *>   raised".
      *>   Nothing was raised in SUB (checking is off there), so nothing propagates to MAIN, whose
      *>   CALL statement has the name enabled: no condition exists for its guard to select.
      *>   cite.py: OK 14.6.13.1.3 GR8 "If checking for the exception condition is not enabled, the
      *>   implementor defines whether or not execution will continue".
      *> MAIN enables EC-BOUND-REF-MOD (the CALL statement is its activating element, with a USE
      *> declarative that would RESUME AT NEXT STATEMENT); SUB does not, and its MOVE WS2(Z:1)
      *> with Z = 0 breaks 8.4.3.3.4 GR5 b) (leftmost position less than 1). The standard names no
      *> outcome for the unchecked violation, so the implementor-defined one here is to END the run
      *> unit (docs/CONFORMANCE.md, the pointer and reference-modification determinations).
      *> Expected: "BEFORE CALL" is displayed, then the run unit ends. The declarative's
      *> "HANDLED" and the "AFTER CALL" a RESUME would reach are NEVER displayed: the defect ran the
      *> declarative for a condition that was never raised in any element, then continued.
      *> Each leg fails alone: the declarative text appears if the stop names the condition to
      *> MAIN's guard; AFTER CALL appears if anything resumes or the violation is ignored.
       >>TURN EC-BOUND-REF-MOD CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6298MAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS PIC X(4) VALUE "ABCD".
       01 N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-REF-MOD.
       H-P.
           DISPLAY "HANDLED " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "BEFORE CALL"
           CALL "P6298SUB" USING WS(1:N)
           DISPLAY "AFTER CALL"
           STOP RUN.
       END PROGRAM P6298MAIN.

       >>TURN EC-BOUND-REF-MOD CHECKING OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6298SUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS2 PIC X(4) VALUE "WXYZ".
       01 Y PIC X.
       01 Z PIC 9 VALUE 0.
       LINKAGE SECTION.
       01 L PIC X.
       PROCEDURE DIVISION USING L.
       SUB-P.
           MOVE WS2(Z:1) TO Y
           DISPLAY "SUB CONTINUED"
           GOBACK.
       END PROGRAM P6298SUB.
*>--- test
*> id: pb6304-function-result-ref-mod-out-of-range
*> rules: [GR-8.4.3.3.4-5]
*> portable: unverified
*>---
      *> kb/Work PB6304 (the Revisit line of kb/Work PB1707). ISO 8.4.3.3.4 GR5b: leftmost-position is a position of the
      *> item, and GR5c: "The sum of leftmost-position and length minus the value one shall be less than or equal to
      *> the number of positions in the data item referenced by identifier-1" (cite.py OK). A user-defined
      *> function's result is a temporary of the RETURNING item's description (8.4.3.2.4 GR1), here PIC X(8), so
      *> (20:5) starts past it and is refused at compile time while checking is off (COBOL2670), as W (20:5) over a
      *> PIC X(8) item is. The function-result path never asked the literal range screen.
      *> WHY THE LEG FAILS. A reference modifier applied to the result without the screen accepts it.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB6304RF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC X(8).
       PROCEDURE DIVISION RETURNING LK-R.
           MOVE "ABCDEFGH" TO LK-R.
           GOBACK.
       END FUNCTION PB6304RF.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6304FUNC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB6304RF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3).
       PROCEDURE DIVISION.
           MOVE FUNCTION PB6304RF (20:5) TO X.
           STOP RUN.
       END PROGRAM PB6304FUNC.
