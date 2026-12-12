      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1c07_evaldir_copy_replace
      *> rules: [GR-7.3.13.4-1]
      *> accept: [2002]
      *> files: [l1c07cb.cpy]
      *> portable: unverified
      *>---
      *> ISO §2023:7.3.13.4 GR1 — text words inside EVALUATE directive text
      *> are subject to COPY and REPLACE matching and replacing.
      *> RULE 7.3.13.4 GR1: "Text-1 and text-2 are not part of the
      *>   EVALUATE compiler directive line. Any text words in text-1 or
      *>   text-2 that do not form a compiler directive line are subject
      *>   to the matching and replacing rules of the COPY statement and
      *>   the REPLACE statement."
      *> cite.py:
      *>   OK  §2023:7.3.13.4 GR1  (General rules)
      *>  OK  §2023:7.3.13.4 GR4b  (General rules)  [GR4 tail]
      *> Support file: l1c07cb.cpy = one line "DISPLAY ZZTAG."
      *> EXPECTED OUTPUT, DERIVED:
      *>   GR1-REPLACE-OK  subject 1 matches >>WHEN 1, so its text-1 is
      *>                   included; the REPLACE statement in it acts on
      *>                   the following text word FOOTAG (GR1).
      *>   GR1-COPY-OK     the COPY ... REPLACING in text-1 is processed
      *>                   and replaces ZZTAG in the library text (GR1).
      *>   GR1-REPLACE-OK  after END-EVALUATE the REPLACE from text-1 is
      *>                   still in effect; the REPLACE in the omitted
      *>                   WHEN OTHER text-2 never enters the resultant
      *>                   text, so it does not supersede it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C07C.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>EVALUATE 1
       >>WHEN 1
           REPLACE ==FOOTAG== BY =="GR1-REPLACE-OK"==.
           DISPLAY FOOTAG.
           COPY l1c07cb REPLACING ==ZZTAG== BY =="GR1-COPY-OK"==.
       >>WHEN OTHER
           REPLACE ==FOOTAG== BY =="OMITTED-REPLACE"==.
       >>END-EVALUATE
           DISPLAY FOOTAG.
           GOBACK.
       END PROGRAM L1C07C.
      *>--- test
      *> id: l1c07_evaldir_numeric_literal_operand
      *> rules: [GR-7.3.13.4-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:7.3.13.4 GR2 — a single numeric literal operand of the
      *> EVALUATE directive is a literal (keeps its fraction), not an
      *> arithmetic-expression (which is truncated to an integer).
      *> RULE 7.3.13.4 GR2: "If an operand of the EVALUATE directive
      *>   consists of a single numeric literal, that operand is treated
      *>   as a literal, not as an arithmetic-expression."
      *> RULE 7.3.6.3 GR3: "The final result of the arithmetic
      *>   expression shall be truncated to the integer part of the
      *>   value ..."
      *> cite.py:
      *>   OK  §2023:7.3.13.4 GR2  (General rules)
      *>   OK  §2023:7.3.6.3 GR3  (General rules)
      *>   OK  §2023:7.3.13.4 GR4b  (General rules)
      *> EXPECTED OUTPUT, DERIVED:
      *>   A-LIT-1.5         subject 1.5 is a literal (GR2): not = 1,
      *>                     = 1.5.
      *>  B-EXPR-TRUNC-1    subject 1.5 + 0 is an arithmetic-expression
      *>                    truncated to 1 (7.3.6.3 GR3): not = literal
      *>                    1.5, = 1.
      *>  C-OBJ-EXPR-TRUNC  subject 3; object literal 3.7 is 3.7 (GR2)
      *>                    so not equal; object 3.7 + 0 truncates to 3.
      *>  D-RANGE-LIT       subject 1.5 not in 1 THRU 1.2, in 1.4 THRU
      *>                    1.6 (literal range ends keep fractions).
      *>  E-SIGNED-LIT      subject -1.5 (signed numeric literal): not
      *>                    = -1, = -1.5.
      *>   F-DIV-TRUNC-3     subject 7 / 2 = 3.5 truncated to 3: not =
      *>                     literal 3.5, = 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C07D.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>EVALUATE 1.5
       >>WHEN 1
           DISPLAY "A-WRONG-1".
       >>WHEN 1.5
           DISPLAY "A-LIT-1.5".
       >>WHEN OTHER
           DISPLAY "A-WRONG-OTHER".
       >>END-EVALUATE
       >>EVALUATE 1.5 + 0
       >>WHEN 1.5
           DISPLAY "B-WRONG-1.5".
       >>WHEN 1
           DISPLAY "B-EXPR-TRUNC-1".
       >>WHEN OTHER
           DISPLAY "B-WRONG-OTHER".
       >>END-EVALUATE
       >>EVALUATE 3
       >>WHEN 3.7
           DISPLAY "C-WRONG-3.7".
       >>WHEN 3.7 + 0
           DISPLAY "C-OBJ-EXPR-TRUNC".
       >>WHEN OTHER
           DISPLAY "C-WRONG-OTHER".
       >>END-EVALUATE
       >>EVALUATE 1.5
       >>WHEN 1 THRU 1.2
           DISPLAY "D-WRONG-LOW".
       >>WHEN 1.4 THRU 1.6
           DISPLAY "D-RANGE-LIT".
       >>WHEN OTHER
           DISPLAY "D-WRONG-OTHER".
       >>END-EVALUATE
       >>EVALUATE -1.5
       >>WHEN -1
           DISPLAY "E-WRONG-1".
       >>WHEN -1.5
           DISPLAY "E-SIGNED-LIT".
       >>WHEN OTHER
           DISPLAY "E-WRONG-OTHER".
       >>END-EVALUATE
       >>EVALUATE 7 / 2
       >>WHEN 3.5
           DISPLAY "F-WRONG-3.5".
       >>WHEN 3
           DISPLAY "F-DIV-TRUNC-3".
       >>WHEN OTHER
           DISPLAY "F-WRONG-OTHER".
       >>END-EVALUATE
           GOBACK.
       END PROGRAM L1C07D.
      *>--- test
      *> id: l1c07_evaldir_boolean_operands
      *> rules: [GR-7.3.13.4-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:7.3.13.4 GR3 — boolean-expression subject and object of
      *> the EVALUATE directive are evaluated per 7.3.7 (-> 8.8.2).
      *> RULE 7.3.13.4 GR3: "Boolean-expression-1 and
      *>   boolean-expression-2 are evaluated in accordance with 7.3.7,
      *>   Compile-time boolean expressions."
      *> RULE 7.3.7.3 GR1: "The order of precedence and the rules for
      *>   evaluation of compile-time boolean expressions are shown in
      *>   8.8.2, Boolean expressions."
      *> RULE 8.8.2 7) b): precedence "1st — negation (B-NOT) 2nd —
      *>   conjunction (B-AND) 3rd — exclusive disjunction (B-XOR)
      *>   4th — inclusive disjunction (B-OR)"
      *> cite.py:
      *>   OK  §2023:7.3.13.4 GR3  (General rules)
      *>   OK  §2023:7.3.7.3 GR1  (General rule)
      *>   OK  §2023:8.8.2 GR7b  (Boolean expressions)
      *> EXPECTED OUTPUT, DERIVED (bitwise, per 8.8.2):
      *>   A-AND-0010         1010 B-AND 0110 = 0010 (not 0001).
      *>   B-NOT-0010         B-NOT 1101 = 0010.
      *>   C-PRECEDENCE-1110  1100 B-OR 1010 B-AND 0110: B-AND first ->
      *>                      1010 B-AND 0110 = 0010; 1100 B-OR 0010 =
      *>                      1110. (Left-to-right would give 0110.)
      *>   D-OBJECT-XOR-0110  object 1100 B-XOR 1010 = 0110 = subject.
      *>  E-XOR-BEFORE-OR    1100 B-OR 1010 B-XOR 1000: B-XOR first ->
      *>                     0010; 1100 B-OR 0010 = 1110. (Left-to-right
      *>                     would give 0110.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C07E.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>EVALUATE B"1010" B-AND B"0110"
       >>WHEN B"0001"
           DISPLAY "A-WRONG-0001".
       >>WHEN B"0010"
           DISPLAY "A-AND-0010".
       >>WHEN OTHER
           DISPLAY "A-WRONG-OTHER".
       >>END-EVALUATE
       >>EVALUATE B-NOT B"1101"
       >>WHEN B"0010"
           DISPLAY "B-NOT-0010".
       >>WHEN OTHER
           DISPLAY "B-WRONG-OTHER".
       >>END-EVALUATE
       >>EVALUATE B"1100" B-OR B"1010" B-AND B"0110"
       >>WHEN B"0110"
           DISPLAY "C-WRONG-LEFT-TO-RIGHT".
       >>WHEN B"1110"
           DISPLAY "C-PRECEDENCE-1110".
       >>WHEN OTHER
           DISPLAY "C-WRONG-OTHER".
       >>END-EVALUATE
       >>EVALUATE B"0110"
       >>WHEN B"1100" B-XOR B"1010"
           DISPLAY "D-OBJECT-XOR-0110".
       >>WHEN OTHER
           DISPLAY "D-WRONG-OTHER".
       >>END-EVALUATE
       >>EVALUATE B"1100" B-OR B"1010" B-XOR B"1000"
       >>WHEN B"0110"
           DISPLAY "E-WRONG-LEFT-TO-RIGHT".
       >>WHEN B"1110"
           DISPLAY "E-XOR-BEFORE-OR".
       >>WHEN OTHER
           DISPLAY "E-WRONG-OTHER".
       >>END-EVALUATE
           GOBACK.
       END PROGRAM L1C07E.
      *>--- test
      *> id: l1c07_evaldir_fmt1_other_nomatch
      *> rules: [GR-7.3.13.4-5, GR-7.3.13.4-6]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:7.3.13.4 GR5 GR6 — format 1 EVALUATE directive with no
      *> TRUE WHEN: WHEN OTHER text-2 included; with no WHEN OTHER,
      *> every WHEN text-1 omitted.
      *> RULE 7.3.13.4 GR5: "If no WHEN phrase evaluates to TRUE, all
      *>   lines of text-2 associated with the WHEN OTHER phrase, if
      *>   specified, are included in the resultant text. All lines of
      *>   text-1 associated with other WHEN phrases are omitted from
      *>   the resultant text."
      *> RULE 7.3.13.4 GR6: "If the END-EVALUATE phrase is reached
      *>   without any WHEN phrase evaluating to TRUE, and without
      *>   encountering a WHEN OTHER phrase, all lines of text-1
      *>   associated with all WHEN phrases are omitted from the
      *>   resultant text."
      *> cite.py:
      *>   OK  §2023:7.3.13.4 GR5  (General rules)
      *>   OK  §2023:7.3.13.4 GR6  (General rules)
      *> EXPECTED OUTPUT, DERIVED:
      *>   A-OTHER-LINE-1   subject 5: not = 1, not in 2 THRU 4, so
      *>   A-OTHER-LINE-2   every line of WHEN OTHER text-2 is included
      *>                    and both WHEN text-1s omitted (GR5).
      *>  A-AFTER          text after END-EVALUATE is ordinary text.
      *>  B-AFTER-NO-OTHER subject 5 matches neither WHEN 1 nor WHEN 2
      *>                   and there is no WHEN OTHER: both text-1s are
      *>                   omitted (GR6); only the following line shows.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C07F.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>EVALUATE 5
       >>WHEN 1
           DISPLAY "A-WRONG-1".
       >>WHEN 2 THRU 4
           DISPLAY "A-WRONG-2-4".
       >>WHEN OTHER
           DISPLAY "A-OTHER-LINE-1".
           DISPLAY "A-OTHER-LINE-2".
       >>END-EVALUATE
           DISPLAY "A-AFTER".
       >>EVALUATE 5
       >>WHEN 1
           DISPLAY "B-WRONG-1".
       >>WHEN 2
           DISPLAY "B-WRONG-2".
       >>END-EVALUATE
           DISPLAY "B-AFTER-NO-OTHER".
           GOBACK.
       END PROGRAM L1C07F.
      *>--- test
      *> id: l1c07_evaldir_alnum_equality
      *> rules: [GR-7.3.13.4-7]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:7.3.13.4 GR7 — alphanumeric / national literal subject of
      *> the EVALUATE directive: binary per-character equality, and
      *> literals of unequal length are unequal (no space padding).
      *> RULE 7.3.13.4 GR7: "If literal-1 is an alphanumeric or national
      *>   literal, a character by character comparison for equality
      *>   based on the binary value of each character's encoding is
      *>   used. If the literals are of unequal length they are not
      *>   equal."
      *> cite.py:
      *>   OK  §2023:7.3.13.4 GR7  (General rules)
      *> EXPECTED OUTPUT, DERIVED:
      *>  A-EXACT           "ABC" vs "ABC ": unequal length, not equal;
      *>                    vs "abc": encodings differ (no collating
      *>                    sequence, no case folding), not equal;
      *>                    vs "ABC": equal.
      *>  B-UNEQUAL-LENGTH  "AB " vs "AB": unequal length, not equal
      *>                    (a run-time comparison would pad with spaces
      *>                    and call them equal), so WHEN OTHER.
      *>  C-NATIONAL-EXACT  N"XY" vs N"XY ": unequal length, not equal;
      *>                    vs N"XY": equal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C07G.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>EVALUATE "ABC"
       >>WHEN "ABC "
           DISPLAY "A-WRONG-PADDED".
       >>WHEN "abc"
           DISPLAY "A-WRONG-CASE".
       >>WHEN "ABC"
           DISPLAY "A-EXACT".
       >>WHEN OTHER
           DISPLAY "A-WRONG-OTHER".
       >>END-EVALUATE
       >>EVALUATE "AB "
       >>WHEN "AB"
           DISPLAY "B-WRONG-SHORTER".
       >>WHEN OTHER
           DISPLAY "B-UNEQUAL-LENGTH".
       >>END-EVALUATE
       >>EVALUATE N"XY"
       >>WHEN N"XY "
           DISPLAY "C-WRONG-PADDED".
       >>WHEN N"XY"
           DISPLAY "C-NATIONAL-EXACT".
       >>WHEN OTHER
           DISPLAY "C-WRONG-OTHER".
       >>END-EVALUATE
           GOBACK.
       END PROGRAM L1C07G.
      *>--- test
      *> id: l1c07_evaldir_fmt2_truth
      *> rules: [GR-7.3.13.4-8, GR-7.3.13.4-9, GR-7.3.13.4-10]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:7.3.13.4 GR8 GR9 GR10 — format 2 (EVALUATE TRUE)
      *> directive: first TRUE WHEN only; WHEN OTHER when none; nothing
      *> when none and no WHEN OTHER.
      *> RULE 7.3.13.4 GR8: "For each WHEN phrase in turn, the
      *>   constant-conditional-expression is evaluated in accordance
      *>   with 7.3.8 ... If a WHEN phrase evaluates to TRUE, all lines
      *>   of text-1 associated with that WHEN phrase are included ...
      *>   All lines of text-1 associated with other WHEN phrases of
      *>   that EVALUATE directive and all lines of text-2 associated
      *>   with a WHEN OTHER phrase are omitted ..."
      *> RULE 7.3.13.4 GR9: "If no WHEN phrase evaluates to TRUE, all
      *>   lines of text-2 associated with the WHEN OTHER phrase, if
      *>   specified, are included in the resultant text. ..."
      *> RULE 7.3.13.4 GR10: "If the END-EVALUATE phrase is reached
      *>   without any WHEN phrase evaluating to TRUE, and without
      *>   encountering a WHEN OTHER phrase, all lines of text-1
      *>   associated with all WHEN phrases are omitted ..."
      *> RULE 7.3.8.4.4 GR1: "A defined condition using the IS DEFINED
      *>   syntax evaluates TRUE if compilation-variable-name-1 is
      *>   currently defined."
      *> cite.py:
      *>   OK  §2023:7.3.13.4 GR8  (General rules)
      *>  OK  §2023:7.3.13.4 GR5  (General rules)  [GR9 = GR5 word for word;
      *>                                     cite.py resolves to 5)]
      *>   OK  §2023:7.3.13.4 GR6  (General rules)  [GR10 likewise = GR6]
      *>   OK  §2023:7.3.8.4.4 GR1  (General rule)
      *> EXPECTED OUTPUT, DERIVED (L1C07VV defined as 3):
      *>   A-FIRST-TRUE-1  WHEN L1C07VV > 5 is FALSE; the next WHEN
      *>   A-FIRST-TRUE-2  (L1C07VV IS DEFINED AND L1C07VV = 3) is TRUE:
      *>                   all its text-1 lines included; the later WHEN
      *>                   1 = 1, although TRUE, and WHEN OTHER omitted.
      *>   B-OTHER         L1C07NOPE IS DEFINED FALSE (never defined),
      *>                   "X" = "Y" FALSE -> WHEN OTHER text-2 (GR9).
      *>   C-AFTER-NO-OTHER 1 = 2 FALSE, L1C07VV NOT = 3 FALSE, no WHEN
      *>                   OTHER -> all text-1 omitted (GR10); only the
      *>                   line after END-EVALUATE shows.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C07H.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>DEFINE L1C07VV AS 3
       >>EVALUATE TRUE
       >>WHEN L1C07VV > 5
           DISPLAY "A-WRONG-GT5".
       >>WHEN L1C07VV IS DEFINED AND L1C07VV = 3
           DISPLAY "A-FIRST-TRUE-1".
           DISPLAY "A-FIRST-TRUE-2".
       >>WHEN 1 = 1
           DISPLAY "A-WRONG-LATER-TRUE".
       >>WHEN OTHER
           DISPLAY "A-WRONG-OTHER".
       >>END-EVALUATE
       >>EVALUATE TRUE
       >>WHEN L1C07NOPE IS DEFINED
           DISPLAY "B-WRONG-DEFINED".
       >>WHEN "X" = "Y"
           DISPLAY "B-WRONG-XY".
       >>WHEN OTHER
           DISPLAY "B-OTHER".
       >>END-EVALUATE
       >>EVALUATE TRUE
       >>WHEN 1 = 2
           DISPLAY "C-WRONG-1-2".
       >>WHEN L1C07VV NOT = 3
           DISPLAY "C-WRONG-NOT-3".
       >>END-EVALUATE
           DISPLAY "C-AFTER-NO-OTHER".
           GOBACK.
       END PROGRAM L1C07H.
      *>--- test
      *> id: l1c07_evaldir_thru_through
      *> rules: [SR-7.3.13.3-13]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:7.3.13.3 SR13 — EVALUATE directive: THRU and THROUGH are
      *> equivalent spellings of the range phrase.
      *> RULE 7.3.13.3 SR13: "The words THROUGH and THRU are
      *>   equivalent."
      *> RULE 7.3.13.4 GR4 b): "a TRUE result is returned if the
      *>   selection subject lies in the inclusive range ..."
      *> cite.py:
      *>   OK  §2023:7.3.13.3 SR13  (Syntax rules)
      *>   OK  §2023:7.3.13.4 GR4b  (General rules)
      *> EXPECTED OUTPUT, DERIVED (each block has the same ranges; only
      *> the spelling differs, so SR13 requires the same branch):
      *>   A2-THRU             5 not in 1 THRU 4; 5 in 5 THRU 9.
      *>   B2-THROUGH          5 not in 1 THROUGH 4; 5 in 5 THROUGH 9.
      *>   C2-THRU-LOW-END     9 not in 1 THRU 8; 9 in 9 THRU 12 (the
      *>                       range is inclusive at its low end).
      *>   D1-THROUGH-HIGH-END 4 in 1 THROUGH 4 (inclusive high end).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C07B.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>EVALUATE 5
       >>WHEN 1 THRU 4
           DISPLAY "A1".
       >>WHEN 5 THRU 9
           DISPLAY "A2-THRU".
       >>WHEN OTHER
           DISPLAY "A3".
       >>END-EVALUATE
       >>EVALUATE 5
       >>WHEN 1 THROUGH 4
           DISPLAY "B1".
       >>WHEN 5 THROUGH 9
           DISPLAY "B2-THROUGH".
       >>WHEN OTHER
           DISPLAY "B3".
       >>END-EVALUATE
       >>EVALUATE 9
       >>WHEN 1 THRU 8
           DISPLAY "C1".
       >>WHEN 9 THRU 12
           DISPLAY "C2-THRU-LOW-END".
       >>WHEN OTHER
           DISPLAY "C3".
       >>END-EVALUATE
       >>EVALUATE 4
       >>WHEN 1 THROUGH 4
           DISPLAY "D1-THROUGH-HIGH-END".
       >>WHEN OTHER
           DISPLAY "D2".
       >>END-EVALUATE
           GOBACK.
       END PROGRAM L1C07B.
      *>--- test
      *> id: pb5736-evaluate-when-trailing-semicolon
      *> rules: [SR-7.3.13.3-4]
      *> portable: unverified
      *>---
      *> ISO §2023:7.3.13.3 SR4 - text-1 shall begin on a new line; the
      *>   operand of >>EVALUATE and >>WHEN is "specified entirely on that line".
      *> ISO §2023:7.3.3 SR3 - a compiler directive "may be followed only by
      *>   space characters and an optional inline comment".
      *>   cite.py: OK  §2023:7.3.3 SR3  (Syntax rules)
      *> The semicolon ending the >>WHEN line is neither a space character nor
      *> a comment, so the directive line is malformed, as with a comma. The
      *> lexer hid the semicolon, so the line compiled and ran.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5736EV.
       PROCEDURE DIVISION.
       MAIN-P.
       >>EVALUATE 1
       >>WHEN 1;
           DISPLAY "A".
       >>END-EVALUATE
           STOP RUN.
