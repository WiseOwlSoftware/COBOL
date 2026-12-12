*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1545-hex-alphanumeric-literal-below-2002
*> rules: [FMT-8.3.3.2.2]
*> portable: unverified
*>---
      *> kb/Work PB1545 - the hexadecimal alphanumeric literal X"..." (ISO §2023:8.3.3.2.2 format 2) is a COBOL-2002
      *> literal format: ANSI X3.23-1985 has no hexadecimal literal. VCR row 7.29 states the derived edge. The
      *> literal is written only in a VALUE clause of an alphanumeric item, the one position no data-category
      *> gate covers, so the refusal can come only from the token gate (LiteralScreen.GateFormat).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1545N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC XX VALUE X"4142".
       PROCEDURE DIVISION.
           DISPLAY V
           STOP RUN.
*>--- test
*> id: pb3245-define-literal-unterminated
*> rules: [FMT-8.3.3.2.2]
*> portable: unverified
*>---
*> kb/Work PB3245 - a compiler-directive operand is lexed apart from the
*> compilation group (kb/Work PB1616), and its literal is held to the same
*> rule: ISO 8.3.3.2.2 prints an alphanumeric literal between an opening
*> and a closing quotation symbol, and 6.4.2 lets one stay open at the end
*> of a line only when "terminated by a floating continuation indicator".
*> The >>DEFINE value below never closes; it is refused with the code the
*> same literal draws in the program text, COBOL5563 (it was the generic
*> COBOL1619 "malformed compile-time expression").
>>DEFINE PB3245-GREETING AS "HELLO
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3245DEF.
PROCEDURE DIVISION.
    STOP RUN.
*>--- test
*> id: r03_hexadecimal_national_and_boolean_literals
*> rules: [GR-8.3.3.2.4-1, GR-8.3.3.2.4-4, GR-8.3.3.4.4-5, GR-8.3.3.4.4-6, GR-8.3.3.4.4-7, GR-8.3.3.5.4-4, AR-15.66.3-3, FMT-8.3.3.2.2, FMT-8.3.3.5.2, DOC-A.1-122]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 8.3.3.5.2 Format 2 (hexadecimal-national, NX"...") and 8.3.3.4.2
      *> Format 2 (hexadecimal-boolean, BX"...") had NO lexer rule at all
      *> (fix-queue R03). The lexer's own comment said so: "NX"..." (hex
      *> national) is deferred" / "BX"..." (hex boolean) is deferred".
      *>
      *> THE FAILURE WAS A SILENT WRONG ANSWER, not a parse error. `NX` lexed as
      *> an IDENTIFIER and `"0041"` as a separate string, so in an argument list
      *> one literal became TWO operands. With a data item actually named NX in
      *> scope, nothing complained at all:
      *>     01 NX PIC X(4) VALUE "ZZZZ".
      *>     MOVE FUNCTION MAX(NX"0041") TO R.     *> gave ZZZZ, silently
      *> which is MAX(NX, "0041") - an unrelated item compared against a string.
      *>
      *> THE FIX FOLDS FORMAT 2 INTO THE EXISTING TOKEN rather than adding a new
      *> one, because that is what the standard says: 8.3.3.5.4 GR2 and 8.3.3.4.4
      *> GR2 are ALL-FORMATS rules putting both formats of each literal in one
      *> class and category. 32 call sites already route NATLIT to national and
      *> BOOLLIT to boolean, and all of them stay correct untouched - including
      *> the COBOL-2002 introduction gate, which assertions 9-10 of the negative
      *> fixture r03-hex-national-literal-at-85 pin.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R03HEXLITERALS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NA PIC N(4).
       01 BB PIC 1(8) USAGE BIT.
       01 L  PIC 9(4).
      *> THE TRAP ITEM: a data item named NX is what made the old degradation
      *> silent instead of merely wrong. It stays declared here on purpose.
       01 NX PIC X(4) VALUE "ZZZZ".
       PROCEDURE DIVISION.
       MAIN.
      *> 1-2 - 8.3.3.5.4 GR4: each group of hex digits is one national character.
      *> 8.3.3.5.3 SR5 leaves the digits-per-character to the implementor; D-N1
      *> stores one UTF-16 code unit per national position, so it is FOUR.
           MOVE NX"00410042" TO NA.
           DISPLAY "1=[" NA "]".
           MOVE FUNCTION LENGTH(NX"00410042") TO L.
           DISPLAY "2=" L.
      *> 3 - 8.3.3.4.4 GR5 spells the boolean mapping out digit by digit:
      *> '5' is B"0101" and 'A' is B"1010".
           MOVE BX"5A" TO BB.
           DISPLAY "3=[" BB "]".
      *> 4 - THE REGRESSION CONTROL. One argument, not two - and the NX item
      *> above must NOT be what comes back.
           MOVE FUNCTION MAX(NX"0041") TO NA.
           DISPLAY "4=[" NA "]".
      *> 5 - the keyword-OMITTED function form, which re-parses its argument text
      *> through a different path (FunctionArgFragment) and so is asserted apart.
           MOVE LENGTH(NX"00410042") TO L.
           DISPLAY "5=" L.
      *> 6 - 8.8.3 concatenation of two Format-2 literals.
           MOVE NX"0041" & NX"0042" TO NA.
           DISPLAY "6=[" NA "]".
      *> 7 - lowercase digits and the apostrophe delimiter, both of which the
      *> general format admits.
           MOVE NX'00610062' TO NA.
           DISPLAY "7=[" NA "]".
      *> 8-9 - FORMAT 1 CONTROLS: the existing national and boolean literals must
      *> be untouched by a change that shares their token.
           MOVE N"CD" TO NA.
           DISPLAY "8=[" NA "]".
           MOVE B"11110000" TO BB.
           DISPLAY "9=[" BB "]".
      *> 10 - and the trap item itself still reads as an ordinary data item.
           DISPLAY "10=[" NX "]".
      *> 11-13 - BX HAS NO GROUPING RULE, and that asymmetry is the point.
      *> 8.3.3.4.3 r3 says only "Hexadecimal-digit-1 shall be a hexadecimal
      *> digit", because 8.3.3.4.4 GR5 maps EACH digit independently to four
      *> boolean characters. So an odd digit count is well formed here, while
      *> the same count in X"..." or NX"..." is a COBOL1635 error (see the
      *> negative fixture r03-hex-literal-digit-grouping). A grouping check
      *> written "for symmetry" would reject all three of these.
           MOVE BX"5" TO BB.
           DISPLAY "11=[" BB "]".
           MOVE BX"5AB" TO BB.
           DISPLAY "12=[" BB "]".
      *> 13-14 - zero length, which all three formats admit in a NOTE
      *> (8.3.3.2.3 NOTE 2, 8.3.3.5.3 NOTE 2, 8.3.3.4.3 NOTE). X"" used to be
      *> refused by the lexer's `+` and split like the others. LENGTH of a
      *> zero-length literal is ZERO (8.5.4 item 8 - "a literal whose ...
      *> length at runtime is zero"; 15.50.4 r2/r3 count its positions): the
      *> value 1 this golden first pinned was the fold's Math.Max(1, ...)
      *> clamp, observed rather than derived - corrected with PB61.
           MOVE FUNCTION LENGTH(X"") TO L.
           DISPLAY "13=" L.
           MOVE FUNCTION LENGTH(NX"") TO L.
           DISPLAY "14=" L.
      *> 15-16 - well-formed X"..." controls, the format that already existed.
           MOVE FUNCTION LENGTH(X"4142") TO L.
           DISPLAY "15=" L.
           MOVE BX"" TO BB.
           DISPLAY "16=[" BB "]".
      *> 17-18 - the APOSTROPHE delimiter (8.3.3.2.2 Format 2 prints BOTH
      *> delimiters with the hex sequence OPTIONAL - page rendered, PB59). The
      *> apostrophe arm's `+` used to make X'' split into IDENTIFIER + a
      *> zero-length Format-1 literal; row 17 pins the same LENGTH answer the
      *> X"" row 13 pins, row 18 the well-formed control.
           MOVE FUNCTION LENGTH(X'') TO L.
           DISPLAY "17=" L.
           MOVE FUNCTION LENGTH(X'4142') TO L.
           DISPLAY "18=" L.
           GOBACK.
END PROGRAM R03HEXLITERALS.
*>--- test
*> id: pb1078_assign_hex_and_concat_literal
*> rules: [GR-8.3.3.2.4-2, GR-8.8.3.3-3, SR-12.4.5.2-4]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB1078 - ISO 12.4.5.2 SR4: literal-1 of the ASSIGN clause is an
      *>   alphanumeric literal. The hexadecimal-alphanumeric literal
      *>   (8.3.3.2.2 Format 2) and a concatenation expression of
      *>   alphanumeric operands (8.8.3.3 GR3, "may be used anywhere a
      *>   literal of that class may be used") are alphanumeric literals.
      *> cite.py --check 12.4.5.2 "Literal-1 shall be an alphanumeric
      *>   literal and shall be neither a figurative constant nor a
      *>   zero-length literal" -> OK  12.4.5.2 4)
      *> cite.py --check 8.8.3.3 "A concatenation expression shall be
      *>   equivalent to a literal of the same class and value" -> OK
      *>   8.8.3.3 GR3
      *> Derivation: X"706231303738612E646174" is "pb1078a.dat" and
      *>   "pb1078" & "b.dat" is "pb1078b.dat", so records written
      *>   through F1 and F2 are read back through G1 and G2, which name
      *>   the same files by plain literals: ABC then XYZ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1078.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO X"706231303738612E646174".
           SELECT F2 ASSIGN TO "pb1078" & "b.dat".
           SELECT G1 ASSIGN TO "pb1078a.dat".
           SELECT G2 ASSIGN TO "pb1078b.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(3).
       FD F2.
       01 R2 PIC X(3).
       FD G1.
       01 Q1 PIC X(3).
       FD G2.
       01 Q2 PIC X(3).
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           WRITE R1 FROM "ABC"
           CLOSE F1
           OPEN OUTPUT F2
           WRITE R2 FROM "XYZ"
           CLOSE F2
           OPEN INPUT G1
           READ G1
           DISPLAY Q1
           CLOSE G1
           OPEN INPUT G2
           READ G2
           DISPLAY Q2
           CLOSE G2
           GOBACK.
END PROGRAM PB1078.
*>--- test
*> id: pb399-evaluate-range-class-mix
*> rules: [GR-8.3.3.2.4-2, SR-14.9.13.3-4]
*> portable: unverified
*>---
      *> ISO §2023:14.9.13.3 SR4: "The two operands in a range-expression shall be of the same class and shall
      *> not be of class boolean, message-tag, object, or pointer."  `"A"` is an alphanumeric literal, so of
      *> the class and category alphanumeric (§2023:8.3.3.2); `5` is a numeric literal, so of the class and
      *> category numeric (§2023:8.3.3.3).  Two classes, one range-expression.
      *>
      *> Nothing between the parse and the emit used to ask what class a range's operands were: both ends
      *> went straight to the operand binder and then to `left >= lo AND left <= hi` (kb/Work PB399).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB399RCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN.
           EVALUATE WS-A
               WHEN "A" THRU 5
                   DISPLAY "MATCHED"
               WHEN OTHER
                   DISPLAY "OTHER"
           END-EVALUATE.
           STOP RUN.
*>--- test
*> id: pb1663_inspect_hexadecimal_alphanumeric_literal
*> rules: [GR-8.3.3.2.4-2, SR-14.9.22.3-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB1663 - ISO 14.9.22.3 SR3: "Each literal shall be an
      *>   alphanumeric, boolean, or national literal." The hexadecimal-
      *>   alphanumeric literal (8.3.3.2.2 Format 2) IS an alphanumeric
      *>   literal (8.3.3.2.1: "Alphanumeric literals are of the class and
      *>   category alphanumeric"), so INSPECT accepts it.
      *> cite.py --check 14.9.22.3 "Each literal shall be an alphanumeric,
      *>   boolean, or national literal" -> OK  14.9.22.3 3)
      *> Derivation: X"41" is "A" and X"42" is "B". W = ABAB.
      *>   TALLYING FOR ALL X"42" counts two; REPLACING ALL X"41" BY "<"
      *>   gives <B<B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1663.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "ABAB".
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           INSPECT W TALLYING N FOR ALL X"42"
           DISPLAY "N=" N
           INSPECT W REPLACING ALL X"41" BY "<"
           DISPLAY "W=" W
           GOBACK.
END PROGRAM PB1663.
*>--- test
*> id: pb425_zero_length_literal_move
*> rules: [GR-8.3.3.2.4-3, GR-8.3.3.4.4-4, GR-14.9.25.4-2, GR-14.9.25.4-3]
*> accept: [2014]
*> portable: unverified
*>---
      *> ISO/IEC 1989:2023 §2023:14.9.25.4 GR2 and GR3 — THE ZERO-LENGTH-LITERAL SUBSTITUTION (kb/Work PB425).
      *> GR2: "If literal-1 is an alphanumeric or national zero-length literal and the receiving operand is
      *> other than a dynamic-length elementary item, literal-1 is treated as if it were the figurative
      *> constant SPACE."  GR3: the same sentence for "a boolean zero-length literal" and ZERO.
      *> Every expected value below is COMPUTED FROM THE RULE, receiver by receiver:
      *>   GR2 (a plain "" and an N"" sender) is figurative SPACE, sized to the receiver by §2023:8.3.3.6.4 GR2 and
      *>   then EDITED by §2023:14.9.25.4 GR6 where the receiver edits, so PIC XX/XX shows "  /  " — the insertion
      *>   position takes its own character.  Against a BOOLEAN receiver the fill is the boolean character '0'
      *>   (determination D-B2, CONFORMANCE.md §3: Table 17 gives SPACE category boolean there while
      *>   §2023:8.3.3.6.4 GR5 defines no boolean space, and §2023:14.6.8.6 fills a boolean receiver "with zero fill").
      *>   GR3 (a B"" sender) is figurative ZERO, whose alphanumeric character value is '0' (§2023:8.3.3.6.4 GR4;
      *>   Table 17 gives ZERO against an alphanumeric receiving operand the category alphanumeric), so
      *>   PIC X(3) is "000" and PIC XX/XX is "00/00" — NOT spaces.
      *> Each sender reaches only the receiver categories Table 16 (§2023:14.9.25.3 SR10) admits for its own
      *> category: alphanumeric → all seven; national → boolean/national/numeric; boolean →
      *> alphanumeric(-edited)/boolean/national.  The zero-length literal keeps its OWN category for that
      *> screen — GR2/GR3 substitute a VALUE, not a written figurative constant — which is why B"" into a
      *> numeric receiver is a rejection (conformance-suite/cases/14.9.25-MOVE/pb425-boolean-zero-length-to-numeric).
      *> The boolean and national literal forms and PIC A/1/N receivers are COBOL-2002 additions and the
      *> zero-length literal a COBOL-2014 one (kb/Work PB895, VCR row 7.30), so 2014 is the first edition
      *> that can write this program; the behaviour does not differ by edition above it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB425-ZERO-LEN-LITERAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R-ALPHABETIC PIC A(3) VALUE "ABC".
       01 R-ALNUM      PIC X(3) VALUE "???".
       01 R-ALNUM-ED   PIC XX/XX VALUE "AB/CD".
       01 R-BOOL       PIC 1(4) VALUE B"1111".
       01 R-NAT        PIC N(3) VALUE N"ABC".
       01 R-NUM        PIC 9(3) VALUE 123.
       01 R-NUM-ED     PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 123 TO R-NUM-ED.
      *> ── GR2, the ALPHANUMERIC zero-length literal, at every Table 16 receiver ──
           MOVE "" TO R-ALPHABETIC.
           MOVE "" TO R-ALNUM.
           MOVE "" TO R-ALNUM-ED.
           MOVE "" TO R-BOOL.
           MOVE "" TO R-NAT.
           MOVE "" TO R-NUM.
           MOVE "" TO R-NUM-ED.
           DISPLAY "A-ALPHABETIC=[" R-ALPHABETIC "]".
           DISPLAY "A-ALNUM=[" R-ALNUM "]".
           DISPLAY "A-ALNUMED=[" R-ALNUM-ED "]".
           DISPLAY "A-BOOL=[" R-BOOL "]".
           DISPLAY "A-NAT=[" R-NAT "]".
           DISPLAY "A-NUM=[" R-NUM "]".
           DISPLAY "A-NUMED=[" R-NUM-ED "]".
      *> ── GR2, the NATIONAL zero-length literal ──
           MOVE B"1111" TO R-BOOL.
           MOVE N"ABC" TO R-NAT.
           MOVE 123 TO R-NUM.
           MOVE N"" TO R-BOOL.
           MOVE N"" TO R-NAT.
           MOVE N"" TO R-NUM.
           DISPLAY "N-BOOL=[" R-BOOL "]".
           DISPLAY "N-NAT=[" R-NAT "]".
           DISPLAY "N-NUM=[" R-NUM "]".
      *> ── GR3, the BOOLEAN zero-length literal ──
           MOVE "???" TO R-ALNUM.
           MOVE "AB/CD" TO R-ALNUM-ED.
           MOVE B"1111" TO R-BOOL.
           MOVE N"ABC" TO R-NAT.
           MOVE B"" TO R-ALNUM.
           MOVE B"" TO R-ALNUM-ED.
           MOVE B"" TO R-BOOL.
           MOVE B"" TO R-NAT.
           DISPLAY "B-ALNUM=[" R-ALNUM "]".
           DISPLAY "B-ALNUMED=[" R-ALNUM-ED "]".
           DISPLAY "B-BOOL=[" R-BOOL "]".
           DISPLAY "B-NAT=[" R-NAT "]".
      *> ── THE EQUIVALENCE GR2 STATES: MOVE "" and MOVE SPACE are ONE statement ──
      *> The written SPACE moves into R-NUM-ED's full-width reference-modified view (an alphanumeric item over
      *> the same positions, §2023:8.4.3.3.4 GR6c): §2023:14.9.25.3 SR5 refuses a written SPACE into a numeric or
      *> numeric-edited item at every edition (kb/Work PB3605), which GR2's substituted value is not.
           MOVE 123 TO R-NUM.
           MOVE "" TO R-NUM.
           MOVE 123 TO R-NUM-ED.
           MOVE SPACE TO R-NUM-ED (1:3).
           IF R-NUM = R-NUM-ED
               DISPLAY "SAME-AS-SPACE"
           ELSE
               DISPLAY "DIFFERENT=[" R-NUM "][" R-NUM-ED "]"
           END-IF.
           GOBACK.
END PROGRAM PB425-ZERO-LEN-LITERAL.
*>--- test
*> id: pb895_zero_length_literal
*> rules: [GR-8.3.3.2.4-4]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB895 - the zero-length literal at its introducing edition, COBOL-2014 (VCR row 7.30;
      *> constructs.json zero-length-literal-2014; below 2014 it is COBOL0900, negative
      *> pb895-zero-length-literal-below-2014).
      *>   cite.py --check 8.3.3.1 "If the opening and closing delimiters are contiguous, the length of the
      *>     literal is zero, and it is known as a zero-length literal" -> OK §2023:8.3.3.1
      *>   cite.py --check 8.3.3.2.4 "each of which has the bit configuration specified by one occurrence of
      *>     hex-character-sequence-1" -> OK §2023:8.3.3.2.4 GR4  (whose first sentence makes X"" zero-length too)
      *>   cite.py --check 14.9.25.4 "If literal-1 is an alphanumeric or national zero-length literal and the
      *>     receiving operand is other than a dynamic-length elementary item, literal-1 is treated as if it
      *>     were the figurative constant SPACE" -> OK §2023:14.9.25.4 GR2
      *>   cite.py --check 14.9.11.4 "If an operand is a zero-length data item or a zero-length literal, no
      *>     data is transferred for that operand" -> OK §2023:14.9.11.4 GR1
      *> EXPECTED OUTPUT, DERIVED FROM THE RULES: each MOVE of a zero-length literal (both quotation symbols,
      *> and the hexadecimal format) fills X with SPACE, so X=[   ] three times; the DISPLAY of a zero-length
      *> literal between two brackets transfers nothing for it, so D=[].
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB895Z.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3) VALUE "abc".
       PROCEDURE DIVISION.
           MOVE "" TO X
           DISPLAY "X=[" X "]"
           MOVE "xyz" TO X
           MOVE '' TO X
           DISPLAY "X=[" X "]"
           MOVE "xyz" TO X
           MOVE X"" TO X
           DISPLAY "X=[" X "]"
           DISPLAY "D=[" "" "]"
           GOBACK.
END PROGRAM PB895Z.
*>--- test
*> id: pb1545_hex_alphanumeric_literal
*> rules: [GR-8.3.3.2.4-4, SR-14.9.48.3-1, FMT-8.3.3.2.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1545 - the hexadecimal alphanumeric literal X"..." at its introducing edition, COBOL-2002
      *> (VCR row 7.29; constructs.json hex-alphanumeric-literal-2002; below 2002 it is COBOL0900, negative
      *> pb1545-hex-alphanumeric-literal-below-2002).
      *>   cite.py --check 8.3.3.2.2 "Format 2 (hexadecimal-alphanumeric)" -> OK §2023:8.3.3.2.2
      *>   cite.py --check 8.3.3.2.3 "Each hex-character-sequence-1 shall consist of the number of hexadecimal
      *>     digits" -> OK §2023:8.3.3.2.3 SR6  (two per character here, DOC-A.1-9)
      *>   cite.py --check 8.3.3.2.4 "each of which has the bit configuration specified by one occurrence of
      *>     hex-character-sequence-1" -> OK §2023:8.3.3.2.4 GR4
      *> The literal is written in every position the format allows a literal: a VALUE clause of an
      *> alphanumeric item (no data-category gate sees it there - the gate is on the TOKEN), a DISPLAY operand,
      *> a relation operand, and an UNSTRING delimiter (the hexadecimal neighbour moved here from the COBOL-85
      *> golden 85/pb1181_string_unstring_screen_controls). Both quotation symbols and both digit cases.
      *> EXPECTED OUTPUT, DERIVED FROM THE RULES (each digit pair is one character whose code is the pair's
      *> value, DOC-A.1-9; 41 42 43 44 are A B C D, 2C is the comma):
      *>   V=[AB]       the VALUE X"4142"
      *>   D=[CD]       DISPLAY X'4344'
      *>   EQ           W = x"4a4B" after MOVE "JK" TO W
      *>   U=[AB][CD]   UNSTRING "AB,CD" DELIMITED BY X"2C"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1545H.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC XX VALUE X"4142".
       01 W PIC XX.
       01 S PIC X(5) VALUE "AB,CD".
       01 A PIC XX.
       01 B PIC XX.
       PROCEDURE DIVISION.
           DISPLAY "V=[" V "]"
           DISPLAY "D=[" X'4344' "]"
           MOVE "JK" TO W
           IF W = x"4a4B"
               DISPLAY "EQ"
           ELSE
               DISPLAY "NE"
           END-IF
           UNSTRING S DELIMITED BY X"2C" INTO A B
           DISPLAY "U=[" A "][" B "]"
           GOBACK.
END PROGRAM PB1545H.
*>--- test
*> id: pb1393-concat-operand-hex-grouping
*> rules: [SR-8.3.3.2.3-6, DOC-A.1-9]
*> portable: unverified
*>---
      *> kb/Work PB1393 - ISO 8.3.3.2.3 SR6: "Each hex-character-sequence-1
      *> shall consist of the number of hexadecimal digits that the
      *> implementor has specified as the number of hexadecimal digits that
      *> map to an alphanumeric character" - two here. The rule is the
      *> LITERAL's, wherever it is written; as a concatenation-expression
      *> operand (8.8.3, a concatOperand rather than a nonNumericLiteral)
      *> X"4" used to escape the check and decode to the empty string, so
      *> W was "Z" and LENGTH("Z" & X"4") answered 1. COBOL1635 at every
      *> edition that has the & operator (2002+).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB1393HX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           MOVE "Z" & X"4" TO W.
           DISPLAY W.
           STOP RUN.
*>--- test
*> id: r03-hex-literal-digit-grouping
*> rules: [SR-8.3.3.2.3-6, DOC-A.1-9, DOC-A.1-96, DOC-A.1-98]
*> portable: unverified
*>---
      *> ISO 8.3.3.2.3 rule 6: "Each hex-character-sequence-1 shall consist of
      *> the number of hexadecimal digits that the implementor has specified as
      *> the number of hexadecimal digits that map to an alphanumeric character"
      *> - two, one byte per character. 8.3.3.5.3 rule 5 says the same sentence
      *> for NX"...", where D-N1 stores one UTF-16 code unit per national
      *> position, so it is four.
      *>
      *> BOTH USED TO BE SILENT WRONG ANSWERS (fix-queue R03). The hex decoders
      *> returned "" for a malformed digit count and every caller took that as
      *> the value, so FUNCTION LENGTH(X"414") answered 1 on source the standard
      *> rejects. X"..." had behaved that way since it was introduced; NX"..."
      *> inherited it the moment the token started matching.
      *>
      *> ⚠ THE CHECK IS AT BIND, NOT IN THE LEXER, AND THAT IS DELIBERATE: a
      *> lexer rule refusing an odd digit count would not reject the program - the
      *> token would simply fail to match and `X"414"` would split into an
      *> IDENTIFIER and a STRINGLIT, which is the silent degradation R03 exists to
      *> close. The token must match so that something is left to diagnose.
      *>
      *> BX"..." is NOT here on purpose: 8.3.3.4.3 r3 states no grouping rule,
      *> because 8.3.3.4.4 GR5 maps each digit independently to four boolean
      *> characters. Assertions 11-12 of r03_hexadecimal_national_and_boolean_
      *> literals pin that odd BX counts stay legal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R03GROUPING.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION LENGTH(X"414") TO L.
           DISPLAY "L=" L.
           STOP RUN.
