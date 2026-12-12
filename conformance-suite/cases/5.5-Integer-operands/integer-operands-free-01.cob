*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1890_position_expression_exact
*> rules: [GR-5.5-3, DOC-A.1-124]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB1890 - a subscript or reference-modifier bound that is an
      *> EXPRESSION (or a floating-point item) is tested for integrality on the
      *> value the intermediate HOLDS, never on a copy stored at a fixed width.
      *> ISO 8.4.2.3.4 1) b): "If the evaluation of arithmetic-expression-1 does
      *> not result in an integer, the EC-BOUND-SUBSCRIPT exception condition is
      *> set to exist." 8.4.3.3.4 5) names EC-BOUND-REF-MOD for a
      *> leftmost-position or length that "results in a non-integer value".
      *> 5.5 3) a) leaves "when the operand represents an integer" to the
      *> implementor in native arithmetic; DOC-A.1-124 defines it as the exact
      *> value having no nonzero digit right of the point.
      *> MEASURED BEFORE THE FIX: the value was stored into the 15.4 temporary
      *> (21 integer + 9 fraction digits, TRUNCATION) and tested afterwards, so a
      *> fraction past the 9th digit vanished: T(F) with F COMP-2 2.0000000001,
      *> T(IX + 0.0000000001) and W(1 + 0.0000000001:2) all selected a position
      *> with no condition. Now each raises, the declarative reports it, and
      *> RESUME AT NEXT STATEMENT leaves the receiver unchanged ("77" / "??").
      *> The integral controls (2.0 as COMP-2, IX + 0, 1 + 2 / 2) still select.
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       >>TURN EC-BOUND-REF-MOD CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1890EXACT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F COMP-2 VALUE 2.0000000001.
       01 F2 COMP-2 VALUE 2.0.
       01 TB.
          05 T PIC 9 OCCURS 3.
       01 IX PIC 9 VALUE 2.
       01 W PIC X(5) VALUE "ABCDE".
       01 R PIC 9(2) VALUE 77.
       01 U PIC X(2) VALUE "??".
       PROCEDURE DIVISION.
       DECLARATIVES.
       H-SUB SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       H-SUB-P.
           DISPLAY "CAUGHT=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       H-RM SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-REF-MOD.
       H-RM-P.
           DISPLAY "CAUGHT=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE "123" TO TB.
      *> 1 - a floating-point item whose fraction lies past 9 digits.
           MOVE T (F) TO R.
           DISPLAY "FLOAT-SUB=" R.
      *> 2 - an expression whose fraction lies past 9 digits.
           MOVE T (IX + 0.0000000001) TO R.
           DISPLAY "EXPR-SUB=" R.
      *> 3 - the same expression as a ref-mod leftmost-position.
           MOVE W (1 + 0.0000000001:2) TO U.
           DISPLAY "EXPR-RM=[" U "]".
      *> 4 - integral controls on the same routes.
           MOVE T (F2) TO R.
           DISPLAY "FLOAT-SUB-INT=" R.
           MOVE T (IX + 0) TO R.
           DISPLAY "EXPR-SUB-INT=" R.
           MOVE W (1 + 2 / 2:2) TO U.
           DISPLAY "EXPR-RM-INT=[" U "]".
           GOBACK.
END PROGRAM PB1890EXACT.
*>--- test
*> id: pb1890_position_expression_standard_decimal
*> rules: [GR-5.5-3, DOC-A.1-124]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB1890, the STANDARD-ARITHMETIC arm. ISO 5.5 3) b): under
      *> standard-decimal arithmetic an integer operand "shall be equal to a
      *> standard intermediate data item ... whose decimal fixed-point
      *> representation contains only zeros to the right of the decimal point".
      *> 8.4.2.3.4 1) b) sets EC-BOUND-SUBSCRIPT when the evaluation of the
      *> subscript's expression "does not result in an integer".
      *> The subscript IX + 0.0000000001 is 2.0000000001 in the standard-decimal
      *> intermediate (an SDIDI): not an integer, so the condition exists. Before
      *> kb/Work PB1890 the value was truncated into a 9-fraction-digit temporary
      *> first, whatever the arithmetic mode, and selected occurrence 2 silently.
      *> IX / 1 and 6 / 3 are integers in the SDIDI and select normally.
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1890SD.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB.
          05 T PIC 9 OCCURS 3.
       01 IX PIC 9 VALUE 2.
       01 R PIC 9(2) VALUE 77.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H-SUB SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       H-SUB-P.
           DISPLAY "CAUGHT=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE "123" TO TB.
           MOVE T (IX + 0.0000000001) TO R.
           DISPLAY "SD-SUB=" R.
           MOVE T (IX / 1) TO R.
           DISPLAY "SD-SUB-DIV=" R.
           MOVE T (6 / 3 + 1) TO R.
           DISPLAY "SD-SUB-LIT=" R.
           GOBACK.
END PROGRAM PB1890SD.
*>--- test
*> id: pb6021-integer-n-signed
*> rules: [SR-5.5-1]
*> portable: unverified
*>---
      *> ISO/IEC 1989:2023 §2023:5.5 SR1: an integer-n "shall be unsigned and nonzero unless otherwise specified
      *> in the associated rules" (§2002:5.4 SR1 and §2014:5.5 item 1 the same). No associated rule of any
      *> format otherwise-specifies the sign, so a signed integer-n is refused, once, by the one integer-n screen,
      *> COBOL7737 (kb/Work PB6021), at a position whose rule permits ZERO too (the OCCURS lower bound,
      *> §2023:13.18.38.3 SR16): a permission of zero is none of a sign. It used to be the parse error COBOL0001
      *> with COBOL1941 naming the entry's closed clause list.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6021N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 1.
       01  T.
           05 E               PIC X OCCURS -0 TO 3 DEPENDING ON N.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHED"
           STOP RUN.
*>--- test
*> id: pb859-occurs-zero-times
*> rules: [SR-5.5-1]
*> portable: unverified
*>---
      *> ISO/IEC 1989:2023 §2023:5.5 SR1: "When the term 'integer-n' (n = 1, 2, ...) is used in a general format and
      *> associated rules, it refers to a fixed-point integer literal that shall be unsigned and nonzero unless
      *> otherwise specified in the associated rules." OCCURS Format 1's lone integer-2 has no rule that
      *> otherwise-specifies (§2023:13.18.38.3 SR16 permits zero only for integer-1 of integer-1 TO integer-2), so a
      *> zero is refused by the one integer-n screen, COBOL2386 (kb/Work PB859). It used to be accepted,
      *> lowered, and reported by Roslyn as CS0029 in generated C#. §2023:5.5's rule and the OCCURS format are the
      *> same at every edition, so every edition rejects.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W56IZNEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05 E               PIC X OCCURS 0 TIMES.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHED"
           STOP RUN.
*>--- test
*> id: pb5384-perform-times-refmod
*> rules: [SR-5.5-2, SR-14.9.28.3-2]
*> portable: unverified
*>---
      *> ISO §2023:14.9.28.3 SR2: "Identifier-1 shall be an integer." N2 (1:1) is no integer data item: the
      *> unique data item a reference modification of a numeric item creates is considered "class and category
      *> alphanumeric" (§2023:8.4.3.3.4 GR6), and an integer is "a fixed-point numeric data item" (§2023:5.5 SR2b.2).
      *> kb/Work PB5384: the one integer classifier read the base item's PICTURE through the reference
      *> modification, so this was ACCEPTED and iterated the body twice (the first digit of 23).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5384H.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N2 PIC 99 VALUE 23.
       01 CNT PIC 99 VALUE 0.
       PROCEDURE DIVISION.
           PERFORM COUNT-IT N2 (1:1) TIMES.
           STOP RUN.
       COUNT-IT.
           ADD 1 TO CNT.
*>--- test
*> id: pb169-status-non-integer-numeric-literal
*> rules: [SR-5.5-2, SR-14.9.42.3-3]
*> portable: unverified
*>---
      *> ISO 14.9.42.3 syntax rule 3: "If literal-1 is numeric, it shall be an
      *> integer." The CONDITIONAL is what makes the NON-numeric form legal, and
      *> the same rule bars a numeric one that is not an integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB169N2.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN WITH ERROR STATUS 1.5.
*>--- test
*> id: pb1413-shift-count-not-integer
*> rules: [SR-5.5-2, SR-8.8.2-5]
*> portable: unverified
*>---
      *> kb/Work PB1413 — ISO §2023:8.8.2 SR5: "The second operand shall be an integer operand." §2023:5.5 SR2a: "if that
      *> operand is a literal, it shall be an integer literal", and §2023:8.3.3.3.2: "An integer literal is a fixed-point
      *> numeric literal that contains no decimal point." 1.5 is a single literal, so Table 4's shape is satisfied
      *> and the INTEGER half of rule 5 is what refuses it (COBOL2513; rule 5's first-operand half is
      *> COBOL1511). It compiled clean and shifted by 1 — the count truncated.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W66NSI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A   PIC 1(4) VALUE B"1100".
       01 R   PIC 1(4).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = A B-SHIFT-L 1.5.
           DISPLAY R.
           STOP RUN.
