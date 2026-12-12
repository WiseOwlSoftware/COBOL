      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1c15_linage_counter_qualified
      *> rules: [SR-8.4.3.1.3-11]
      *> accept: [85]
      *>---
      *> ISO §2023:8.4.3.1.3 SR11 — qualified-linage-counter (OF / IN
      *> file-name) selects that file's own LINAGE-COUNTER.
      *> Rule: "Qualified-linage-counter-1 is defined in 8.4.2.2,
      *> Qualification."
      *> cite.py: OK  §2023:8.4.3.1.3 SR11  (Syntax rules)
      *> §2023:8.4.2.2.3 SR8: "LINAGE-COUNTER shall be qualified if more
      *> than one file description entry containing a LINAGE clause
      *> may be referenced within the source element"
      *> cite.py: OK  §2023:8.4.2.2.3 SR8  (Syntax rules)
      *> §2023:13.18.34.4 GR7: "A separate LINAGE-COUNTER is supplied for
      *> each file ... whose file description entry contains a LINAGE
      *> clause." / "The value of LINAGE-COUNTER is automatically set
      *> to one at the time an OPEN statement with the OUTPUT phrase
      *> is executed" / "When the ADVANCING phrase of the WRITE
      *> statement is not specified, the LINAGE-COUNTER is incremented
      *> by the value one."
      *> cite.py: OK  §2023:13.18.34.4 GR7a  (General rules)  [a), d), c)3.]
      *> DERIVATION: both FDs carry LINAGE, so SR8 requires the
      *> qualified forms used here (OF F1, IN F2).
      *>  O1: after OPEN OUTPUT both counters are 1 (7d) -> 1 1.
      *>  W1: F1 gets 3 WRITEs, F2 gets 1, no ADVANCING, so each WRITE
      *>   adds one (7c3): F1 = 1+3 = 4, F2 = 1+1 = 2 -> 4 2.
      *>   A single shared counter would print 05 05 (or equal values).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C15B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "L1C15B1.PRT".
           SELECT F2 ASSIGN TO "L1C15B2.PRT".
       DATA DIVISION.
       FILE SECTION.
       FD F1 LINAGE IS 20 LINES.
       01 R1 PIC X(4).
       FD F2 LINAGE IS 20 LINES.
       01 R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01 C1 PIC 99.
       01 C2 PIC 99.
       01  C1-E PIC Z9.
       01  C2-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2.
           MOVE LINAGE-COUNTER OF F1 TO C1.
           MOVE LINAGE-COUNTER IN F2 TO C2.
           MOVE C1 TO C1-E
           MOVE C2 TO C2-E
           DISPLAY "O1 " C1-E " " C2-E.
           MOVE "AAAA" TO R1.
           WRITE R1.
           WRITE R1.
           WRITE R1.
           MOVE "BBBB" TO R2.
           WRITE R2.
           MOVE LINAGE-COUNTER OF F1 TO C1.
           MOVE LINAGE-COUNTER IN F2 TO C2.
           MOVE C1 TO C1-E
           MOVE C2 TO C2-E
           DISPLAY "W1 " C1-E " " C2-E.
           CLOSE F1 F2.
           EXIT PROGRAM.
       END PROGRAM L1C15B.
      *>--- test
      *> id: pb429_page_counter_receiving
      *> rules: [SR-8.4.3.1.3-12, SR-8.4.3.15.3-1, SR-14.9.25.3-4, 1985-SR-VI.6.19.3-1, 1985-SR-XIII.3.5.5-2]
      *> accept: [85]
      *>---
      *> ⛔ PAGE-COUNTER IS A LEGAL RECEIVING OPERAND, IN EVERY CONTEXT THAT ADMITS AN INTEGER DATA ITEM
      *> (kb/Work PB429). Before this, `MOVE 7 TO PAGE-COUNTER` drew COBOL0899 "PAGE-COUNTER as a
      *> receiving operand (legal) is not yet implemented" — the compiler refusing a program while conceding
      *> in its own diagnostic that the program was right.
      *>
      *> THE RULE. §2023:8.4.3.15.3 SR1: "In the report section, PAGE-COUNTER and LINE-COUNTER may be referenced
      *> only in a SOURCE clause. In the procedure division, PAGE-COUNTER and LINE-COUNTER may be referenced
      *> in any context where an integer data item may appear." SR3 then subtracts one of them, and only one:
      *> "LINE-COUNTER shall not be referenced as a receiving operand." PAGE-COUNTER is therefore admitted as
      *> a receiving operand by the explicit construction of the two rules — and §2023:13.18.37.4 GR6's
      *> parenthetical, "this phrase ensures that PAGE-COUNTER will be one, effective from the start of the
      *> next page (unless procedurally altered)", is the standard naming the very use. §2023:8.4.3.15.4 GR1 makes
      *> the counters "temporary unsigned integer data items of class and category numeric", which is the
      *> receiving profile every store below goes through. The complement is
      *> conformance:cases/8.4.3.15-Report-counters/pb429-line-counter-receiving, which pins SR3 at every edition.
      *>
      *> SR1 NAMES NO STATEMENT, so this golden runs the COUNTER THROUGH THE CONTEXTS, not through MOVE:
      *> each line below is one context that admits an integer data item, and each expected value is the
      *> arithmetic of the statement itself. INITIATE sets PAGE-COUNTER to 1 (§2023:14.9.21.4 GR1c and no page
      *> advance occurs here (one GENERATE on a 60-line page), so the counter's whole history is the program's.
      *>
      *>   MOVE 7 TO PAGE-COUNTER OF RPT1        ->    7   (§2023:14.9.25 — the qualified spelling, §2023:8.4.3.15.3 SR2)
      *>   ADD 3 TO PAGE-COUNTER                 ->   10
      *>   SUBTRACT 4 FROM PAGE-COUNTER          ->    6
      *>   MULTIPLY 2 BY PAGE-COUNTER            ->   12
      *>   DIVIDE 3 INTO PAGE-COUNTER            ->    4   (truncation, §2023:14.9.12.4 — 12 / 3 = 4 exactly)
      *>   COMPUTE PAGE-COUNTER = PAGE-COUNTER + 40 ->   44  (it is a SENDING operand in the same statement)
      *>   ADD 1 2 GIVING PAGE-COUNTER           ->    3   (a GIVING resultant)
      *>   INITIALIZE PAGE-COUNTER               ->    0   (§2023:14.9.20.4 GR6 c: the receiving operand is of
      *>                                                   category Numeric, so the sending operand is the
      *>                                                   figurative constant ZEROES)
      *>   INSPECT WT TALLYING PAGE-COUNTER FOR ALL "X" ->    2  ("AXBXC" holds two X's; §2023:14.9.22.4
      *>                                                   GR12 a: "the content of the data item
      *>                                                   referenced by identifier-2 is incremented by
      *>                                                   one for each occurrence of literal-1 matched",
      *>                                                   and it starts at 0 from the INITIALIZE above)
      *>   UNSTRING ... WITH POINTER PAGE-COUNTER ->    7  (§2023:14.9.48.4 GR13: the pointer is "incremented by
      *>                                                   one for each character examined"; it starts at 1,
      *>                                                   "AA," and "BB," are 6 characters, so it ends at 7)
      *>
      *> The report itself is incidental: it exists so the program HAS a PAGE-COUNTER (§2023:8.4.3.15.1 — "generated
      *> automatically and exist independently for each report"), and one GENERATE proves the engine still runs
      *> after the counter has been assigned.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB429PCR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb429pcr.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS RPT1.
       WORKING-STORAGE SECTION.
       01  W      PIC 9999 VALUE 0.
       01  WT     PIC X(5) VALUE "AXBXC".
       01  WS-SRC PIC X(11) VALUE "AA,BB,CC,DD".
       01  WS-A   PIC X(2).
       01  WS-B   PIC X(2).
       01  W-E PIC ZZZ9.
       REPORT SECTION.
       RD  RPT1 PAGE LIMIT 60 LINES.
       01  DETAIL-LINE TYPE IS DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE RPT1.
           GENERATE DETAIL-LINE.
           MOVE 7 TO PAGE-COUNTER OF RPT1.
           MOVE PAGE-COUNTER TO W.
           MOVE W TO W-E
           DISPLAY "MOVE=" W-E.
           ADD 3 TO PAGE-COUNTER.
           MOVE PAGE-COUNTER TO W.
           MOVE W TO W-E
           DISPLAY "ADD=" W-E.
           SUBTRACT 4 FROM PAGE-COUNTER.
           MOVE PAGE-COUNTER TO W.
           MOVE W TO W-E
           DISPLAY "SUB=" W-E.
           MULTIPLY 2 BY PAGE-COUNTER.
           MOVE PAGE-COUNTER TO W.
           MOVE W TO W-E
           DISPLAY "MUL=" W-E.
           DIVIDE 3 INTO PAGE-COUNTER.
           MOVE PAGE-COUNTER TO W.
           MOVE W TO W-E
           DISPLAY "DIV=" W-E.
           COMPUTE PAGE-COUNTER = PAGE-COUNTER + 40.
           MOVE PAGE-COUNTER TO W.
           MOVE W TO W-E
           DISPLAY "COMPUTE=" W-E.
           ADD 1 2 GIVING PAGE-COUNTER.
           MOVE PAGE-COUNTER TO W.
           MOVE W TO W-E
           DISPLAY "GIVING=" W-E.
           INITIALIZE PAGE-COUNTER.
           MOVE PAGE-COUNTER TO W.
           MOVE W TO W-E
           DISPLAY "INITIALIZE=" W-E.
           INSPECT WT TALLYING PAGE-COUNTER FOR ALL "X".
           MOVE PAGE-COUNTER TO W.
           MOVE W TO W-E
           DISPLAY "TALLY=" W-E.
           MOVE 1 TO PAGE-COUNTER.
           UNSTRING WS-SRC DELIMITED BY ","
               INTO WS-A WS-B
               WITH POINTER PAGE-COUNTER.
           MOVE PAGE-COUNTER TO W.
           MOVE W TO W-E
           DISPLAY "POINTER=" W-E.
           TERMINATE RPT1.
           CLOSE RPT.
           EXIT PROGRAM.
       END PROGRAM PB429PCR.
      *>--- test
      *> id: pb1455_qualified_subscripted_subscript
      *> rules: [SR-8.4.3.1.3-3, FMT-8.4.2.2.2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB1455 (+PB1426) - the subscripts of a qualified identifier follow the WHOLE qualified name.
      *>
      *> THE RULE. ISO/IEC 1989:2023 8.4.2.3.2 Format 1 prints `qualified-data-name-1 [ ( subscript ... ) ]`
      *> (Format 2 the condition-name twin), and 8.4.3.1.2 Format 3 prints `identifier-1 reference-modifier-1`, so
      *> every qualifier comes first, then the subscripts, then the reference modifier. The misordered spelling
      *> `E (1) OF T` is refused (negative pb1455-subscript-before-qualifier). This positive pins the standard
      *> order in the one position the compiler got WRONG: a qualified, subscripted identifier used AS A SUBSCRIPT.
      *> The splitter that decides whether a '(' belongs to the name before it asked only the LAST word - `T`, a
      *> group with no OCCURS - so `X (E OF T OF G (2))` became two subscripts of X and was refused COBOL2270.
      *> 8.4.2.3.3 SR2 asks it of qualified-data-name-1, which here is `E OF T OF G`, a table element.
      *> Accepted from 2002: a subscripted subscript is the 2002 arithmetic-expression subscript, refused at
      *> 85 (§1985:IV.4.3.8.2.3 SR5 permits data-name-2 qualification only; kb/Work PB5564).
      *>
      *> EXPECTED OUTPUT, computed from the rules (8.4.2.3.4 GR1b: the subscript is the value of the expression):
      *>   BBBB    E OF T OF G (2) = 2, so X (2)
      *>   CCCC    E OF H (1) = 3 (T omitted - 8.4.2.2.1: "All available qualifiers need not be specified so long
      *>           as uniqueness is established"), so X (3)
      *>   AAAA    E IN T IN H (2) = 1, so X (1)
      *>   BC      S OF G (2:2): two characters of "ABCD" from position 2
      *>   E-TWO   E OF T OF G (2) is 2, the value of condition-name E-TWO
      *>   WXYZ    MOVE "WXYZ" TO X (E OF T OF G (3)) is a move to X (3)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1455P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 T.
             10 E PIC 9 OCCURS 3.
                88 E-TWO VALUE 2.
          05 S PIC X(4) VALUE "ABCD".
       01 H.
          05 T.
             10 E PIC 9 OCCURS 3.
       01 XS.
          05 X PIC X(4) OCCURS 3.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 1 TO E OF T OF G (1)
           MOVE 2 TO E OF T OF G (2)
           MOVE 3 TO E OF T OF G (3)
           MOVE 3 TO E OF T OF H (1)
           MOVE 1 TO E OF H (2)
           MOVE "AAAA" TO X (1)
           MOVE "BBBB" TO X (2)
           MOVE "CCCC" TO X (3)
           DISPLAY X (E OF T OF G (2))
           DISPLAY X (E OF H (1))
           DISPLAY X (E IN T IN H (2))
           DISPLAY S OF G (2:2)
           IF E-TWO OF T OF G (2)
               DISPLAY "E-TWO"
           END-IF
           MOVE "WXYZ" TO X (E OF T OF G (3))
           DISPLAY X (3)
           GOBACK.
       END PROGRAM PB1455P.
      *>--- test
      *> id: pb428-inline-method-invocation-below-2002
      *> rules: [SR-8.4.3.1.3-5, SR-14.9.25.3-3]
      *> portable: unverified
      *>---
      *> The REJECT half of conformance:cases/8.4.3.1-Identifier/pb428_inline_method_invocation.
      *> An inline method invocation (ISO §2023:8.4.3.4 — the §2023:8.4.3.1.2 Format 4
      *> identifier) belongs to the object-orientation facility, which this
      *> compiler gates at COBOL-2002 throughout. THE EDGE IS DERIVED, NOT
      *> QUOTED (the repo holds no 2002 or 2014 text): §2023:A.4.10 lists exactly
      *> three OPTIONAL object-orientation elements and inline method
      *> invocation is NOT among them, so it is mandatory OO surface; Annex E
      *> itemizes the 2014→2023 delta and does not list it; and §2023:8.4.3.4.4 GR1 defines the
      *> construct as the equivalent INVOKE statement, itself a 2002
      *> introduction.  kb/Work PB428.
      *> ⛔ THE POINT OF THIS FIXTURE IS THAT THE EDITION IS NAMED. Before the
      *> fix the §2023:8.7.4 invocation operator '::' had no lexer token at all, so
      *> the construct drew three raw COBOL0001 errors about a colon at EVERY
      *> edition — and the superseded construct row recorded exactly that as a
      *> permanent residue ("no distinctive token"). '::' IS a distinctive
      *> token, so the below-2002 answer is COBOL0900 naming the construct.
      *> The .err names 0900; the same compile also draws 0900 for REPOSITORY
      *> CLASS, INVOKE, USAGE OBJECT REFERENCE and the CLASS-ID unit, which is
      *> expected — every one of them is the same 2002 OO band.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB428N1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB428NC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE PB428NC.
       01 W   PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB428NC "NEW" RETURNING OBJ.
           MOVE OBJ :: "GETNAME" TO W.
           DISPLAY W.
           STOP RUN.
       END PROGRAM PB428N1.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB428NC INHERITS FROM BASE.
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
       END CLASS PB428NC.
      *>--- test
      *> id: pb1427_null_operand_model
      *> rules: [SR-8.4.3.1.3-9, SR-8.4.3.10.3-1, GR-8.4.3.10.4-1, GR-8.4.3.10.4-3, FMT-8.4.3.10.2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB1427 - the predefined NULL is an IDENTIFIER, never a
      *> figurative constant, and it binds only where 8.4.3.10.3 SR1
      *> admits it. This golden runs the admitted INITIALIZE, SET and
      *> relation slots (the CALL / function / INVOKE argument slots are
      *> pb1630_null_argument_crossing); the refused slots are the
      *> negatives pb1427-null-*.
      *> RULE (8.4.3.1.2): "Format 8 (predefined-address)".
      *> RULE (8.4.3.10.3 SR1a): "If the class of the associated data
      *> item is pointer, it may be used only as a sending operand in an
      *> INITIALIZE or a SET statement ... or in a pointer-or-object-
      *> reference relation condition".
      *> RULE (14.9.20.3 SR3): "For each DATA-POINTER, FUNCTION-POINTER,
      *> MESSAGE-TAG, OBJECT-REFERENCE, or PROGRAM-POINTER phrase
      *> specified as the category-name in the REPLACING phrase,
      *> identifier-2 shall be specified." - NULL IS identifier-2.
      *> RULE (14.9.20.4 GR4): "If the category of a receiving-operand
      *> is data-pointer, function-pointer, message-tag, object-
      *> reference, or program-pointer, the implicit statement is:" a
      *> SET receiving-operand TO NULL here.
      *> RULE (8.4.3.10.4 GR1/GR3): NULL "references a data item of
      *> category data-pointer that contains the null address" (GR3:
      *> program-pointer), so each item compares equal to NULL after.
      *> cite.py --check 8.4.3.10.3 "it may be used only as a sending
      *>   operand in an INITIALIZE or a SET statement" -> OK 1) a)
      *> cite.py --check 14.9.20.3 "For each DATA-POINTER" -> OK 3)
      *> cite.py --check 14.9.20.4 "If the category of a receiving-
      *>   operand is data-pointer" -> OK 4)
      *> Before the fix INITIALIZE ... REPLACING ... BY NULL was refused
      *> COBOL1982 (NULL read as literal-1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1427M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WX PIC X VALUE "A".
       01 WP USAGE POINTER.
       01 WQ USAGE PROGRAM-POINTER.
       01 WO USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           SET WP TO ADDRESS OF WX
           SET WQ TO ENTRY "PB1427M"
           IF WP = NULL DISPLAY "P0 NULL" ELSE DISPLAY "P0 ADDR".
           IF WQ = NULL DISPLAY "Q0 NULL" ELSE DISPLAY "Q0 ADDR".
           INITIALIZE WP REPLACING DATA-POINTER DATA BY NULL
           INITIALIZE WQ REPLACING PROGRAM-POINTER DATA BY NULL
           INITIALIZE WO REPLACING OBJECT-REFERENCE DATA BY NULL
           IF WP = NULL DISPLAY "P1 NULL" ELSE DISPLAY "P1 ADDR".
           IF NULL = WQ DISPLAY "Q1 NULL" ELSE DISPLAY "Q1 ADDR".
           IF WO = NULL DISPLAY "O1 NULL" ELSE DISPLAY "O1 SET".
           SET WP TO ADDRESS OF WX
           IF WP NOT = NULL DISPLAY "P2 ADDR" ELSE DISPLAY "P2 NULL".
           EVALUATE WP
               WHEN NULL DISPLAY "P3 NULL"
               WHEN OTHER DISPLAY "P3 ADDR"
           END-EVALUATE
           SET WP TO NULL
           EVALUATE WP
               WHEN NULL DISPLAY "P4 NULL"
               WHEN OTHER DISPLAY "P4 ADDR"
           END-EVALUATE
           GOBACK.
       END PROGRAM PB1427M.
