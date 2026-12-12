      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb550_redefines_value_placement
      *> rules: [SR-13.18.63.3-12, 1985-SR-II.4.2-1, 1985-GR-VI.5.15.6-2]
      *> accept: [85]
      *>---
      *> ISO/IEC 1989:2023 13.18.63.3 SR12 (kb/Work PB550): "The VALUE clause shall not be specified in a data
      *> description entry that contains a REDEFINES clause or in an entry that is subordinate to an entry
      *> containing a REDEFINES clause." The rule's LEGAL neighbours, each of which a careless screen refuses:
      *>   the redefined ANCHOR A keeps its VALUE; the REDEFINES entry B carries none; the level-88 BZ under B
      *>   is format 3, which SR24 does not bring under SR12; C follows B but is not subordinate to it.
      *> WHY EACH LINE CAN FAIL:
      *>   INIT=    A's VALUE initializes the area B shares (13.18.44.4 GR1): [AAAA|AAAA|C].
      *>   BZ-1=    N - the area holds AAAA, not BZ's ZZZZ.
      *>   BZ-2=    Y after MOVE "ZZZZ" TO B, and A reads ZZZZ through the same area.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB550RVPOS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
           05 A PIC X(4) VALUE "AAAA".
           05 B REDEFINES A PIC X(4).
              88 BZ VALUE "ZZZZ".
           05 C PIC X VALUE "C".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "INIT=[" A "|" B "|" C "]"
           IF BZ DISPLAY "BZ-1=Y" ELSE DISPLAY "BZ-1=N" END-IF
           MOVE "ZZZZ" TO B
           IF BZ DISPLAY "BZ-2=Y " A ELSE DISPLAY "BZ-2=N " A END-IF
           EXIT PROGRAM.
       END PROGRAM PB550RVPOS.
      *>--- test
      *> id: l1_value_values_equivalent_2002
      *> rules: [SR-13.18.63.3-17]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.63.3 SR17 — "The words VALUE and VALUES are
      *> equivalent." — THE GATE-BOUNDARY COPY, compiled at --std 2002.
      *>
      *> The rule is printed in the FORMAT 2 (table) block and SR24
      *> ("Syntax rules 10 and 17 above apply") imports it into
      *> FORMAT 3. Format 2 is a COBOL-2002 introduction, so 2002 is
      *> the EARLIEST edition this row claims: this copy is what goes
      *> red if the Format-2 gate ever drifts upward to 2014/2023, and
      *> the 2023 copy (l1_value_values_equivalent) is what goes red if
      *> the equivalence itself drifts at the default edition. The two
      *> assert the same four lines because the words are ONE token
      *> position with no version predicate on either side.
      *>
      *> DERIVED EXPECTATIONS — from the rule text, not from a run:
      *>  T1 §2023:13.18.63.4 GR12 initializes the element named by
      *>     subscript-1 (= 1) to "AB"; GR13 reuses the literal until
      *>     the element named by subscript-2 (= 3) is initialized, so
      *>     all three elements hold "AB"  =>  "ABABAB".
      *>  T2 Two literals over four elements: GR12 gives element 1
      *>     "A" and element 2 "B"; GR13 reuses the list in order
      *>     through element 4  =>  "ABAB".
      *>  C-IN / C-OUT §2023:8.8.4.5.3 GR3 — the test is true if one of the
      *>     values of the condition-name equals its conditional
      *>     variable. CV = 3 is one of {1,2,3} => T; 7 is not => F.
      *>
      *> §2023:5.2.3 (Optional words) makes IS and ARE optional, so G-C vs
      *> G-D differ in EXACTLY the one word the rule is about.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1VAL72.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> Format 2, one literal over three elements — four legal heads.
       01  G-A.
           05  TA PIC X(2) OCCURS 3 VALUE IS "AB" FROM (1) TO (3).
       01  G-B.
           05  TB PIC X(2) OCCURS 3 VALUES ARE "AB" FROM (1) TO (3).
       01  G-C.
           05  TC PIC X(2) OCCURS 3 VALUE "AB" FROM (1) TO (3).
       01  G-D.
           05  TD PIC X(2) OCCURS 3 VALUES "AB" FROM (1) TO (3).
      *> Format 2, a two-literal list reused over four elements.
       01  G-E.
           05  TE PIC X OCCURS 4 VALUE "A" "B" FROM (1) TO (4).
       01  G-F.
           05  TF PIC X OCCURS 4 VALUES "A" "B" FROM (1) TO (4).
      *> Format 3 (SR24 imports SR17) — the same list, both words.
       01  CVA PIC 9 VALUE 3.
           88  CNA VALUE 1 2 3.
       01  CVB PIC 9 VALUE 3.
           88  CNB VALUES 1 2 3.
       01  R-A PIC X VALUE "F".
       01  R-B PIC X VALUE "F".
       PROCEDURE DIVISION.
       MAIN-P.
           IF G-A = G-B AND G-A = G-C AND G-A = G-D
               DISPLAY "SR17-T1=OK " G-A
           ELSE
               DISPLAY "SR17-T1=BAD " G-A " " G-B " " G-C " " G-D
           END-IF
           IF G-E = G-F
               DISPLAY "SR17-T2=OK " G-E
           ELSE
               DISPLAY "SR17-T2=BAD " G-E " " G-F
           END-IF
           MOVE "F" TO R-A
           MOVE "F" TO R-B
           IF CNA MOVE "T" TO R-A END-IF
           IF CNB MOVE "T" TO R-B END-IF
           IF R-A = R-B
               DISPLAY "SR17-C-IN=OK " R-A
           ELSE
               DISPLAY "SR17-C-IN=BAD " R-A " " R-B
           END-IF
           MOVE 7 TO CVA
           MOVE 7 TO CVB
           MOVE "F" TO R-A
           MOVE "F" TO R-B
           IF CNA MOVE "T" TO R-A END-IF
           IF CNB MOVE "T" TO R-B END-IF
           IF R-A = R-B
               DISPLAY "SR17-C-OUT=OK " R-A
           ELSE
               DISPLAY "SR17-C-OUT=BAD " R-A " " R-B
           END-IF
           GOBACK.
       END PROGRAM L1VAL72.
      *>--- test
      *> id: pb5181-through-all-literal-descending
      *> rules: [SR-13.18.63.3-26]
      *> portable: unverified
      *>---
      *> kb/Work PB5181 - §2023:13.18.63.3 SR26 (cite.py --check OK): "the value of
      *> literal-2 shall be less than the value of literal-3" when THROUGH is
      *> specified; §1985:VI.5.15.5 GR2 says it for COBOL-85 ("Wherever the THRU
      *> phrase is used, literal-2 must be less than literal-3"), and a
      *> figurative constant may stand wherever "literal" is printed
      *> (§1985:IV.4.2.2.2.3). ALL "Z" repeats to the item size and so follows ALL "A" in the native sequence.
      *> The range was accepted and the condition-name never true.
      *> Fails if: the program compiles at any edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5181AL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X VALUE "M".
           88 C1 VALUE ALL "Z" THRU ALL "A".
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
      *>--- test
      *> id: pb5181-through-figurative-high-low
      *> rules: [SR-13.18.63.3-26]
      *> portable: unverified
      *>---
      *> kb/Work PB5181 - §2023:13.18.63.3 SR26 (cite.py --check OK): "the value of
      *> literal-2 shall be less than the value of literal-3" when THROUGH is
      *> specified; §1985:VI.5.15.5 GR2 says it for COBOL-85 ("Wherever the THRU
      *> phrase is used, literal-2 must be less than literal-3"), and a
      *> figurative constant may stand wherever "literal" is printed
      *> (§1985:IV.4.2.2.2.3). HIGH-VALUE is the highest character of the program collating sequence and LOW-VALUE the lowest (§2023:8.3.3.6.4 GR6, GR7), so literal-2 is greater.
      *> The range was accepted and the condition-name never true.
      *> Fails if: the program compiles at any edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5181HL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X VALUE "M".
           88 C1 VALUE HIGH-VALUE THRU LOW-VALUE.
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
      *>--- test
      *> id: pb5181-through-figurative-space-equal
      *> rules: [SR-13.18.63.3-26]
      *> portable: unverified
      *>---
      *> kb/Work PB5181 - §2023:13.18.63.3 SR26 (cite.py --check OK): "the value of
      *> literal-2 shall be less than the value of literal-3" when THROUGH is
      *> specified; §1985:VI.5.15.5 GR2 says it for COBOL-85 ("Wherever the THRU
      *> phrase is used, literal-2 must be less than literal-3"), and a
      *> figurative constant may stand wherever "literal" is printed
      *> (§1985:IV.4.2.2.2.3). The two ends are equal, and "less than" refuses an equal pair.
      *> The range was accepted and the condition-name never true.
      *> Fails if: the program compiles at any edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5181SP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X VALUE "M".
           88 C1 VALUE SPACE THRU SPACE.
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
      *>--- test
      *> id: pb5181_value_through_figurative_ascending
      *> rules: [SR-13.18.63.3-26]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5181 - the legal side. §2023:13.18.63.3 SR26 (cite.py --check OK):
      *> "the value of literal-2 shall be less than the value of literal-3", and
      *> a figurative constant may stand wherever a format prints "literal"
      *> (§1985:IV.4.2.2.2.3 at 85). HIGH-VALUE is the character with the
      *> highest ordinal position in the program collating sequence and
      *> LOW-VALUE the lowest (§2023:8.3.3.6.4 GR6, GR7), SPACE precedes "Z" and
      *> ALL "A" precedes ALL "Z" in the native sequence, so each range below
      *> ascends. DERIVATION (X = "MMM", native sequence, a literal shorter
      *> than the item is extended with spaces): L1 LOW-VALUE THRU HIGH-VALUE
      *> holds; L2 SPACE THRU "Z" holds ("MMM" is above "   " and below "Z  ");
      *> L3 "A" THRU HIGH-VALUE holds; L4 ALL "A" THRU ALL "Z" holds ("AAA" to
      *> "ZZZ"); L5 SPACE THRU "A" does not ("MMM" is above "A  ").
      *> Fails if: any of these ranges is refused, or answers other than above.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5181OK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(3) VALUE "MMM".
           88 L1 VALUE LOW-VALUE THRU HIGH-VALUE.
           88 L2 VALUE SPACE THRU "Z".
           88 L3 VALUE "A" THRU HIGH-VALUE.
           88 L4 VALUE ALL "A" THRU ALL "Z".
           88 L5 VALUE SPACE THRU "A".
       PROCEDURE DIVISION.
       P1.
           IF L1 DISPLAY "L1 TRUE" ELSE DISPLAY "L1 FALSE".
           IF L2 DISPLAY "L2 TRUE" ELSE DISPLAY "L2 FALSE".
           IF L3 DISPLAY "L3 TRUE" ELSE DISPLAY "L3 FALSE".
           IF L4 DISPLAY "L4 TRUE" ELSE DISPLAY "L4 FALSE".
           IF L5 DISPLAY "L5 TRUE" ELSE DISPLAY "L5 FALSE".
           EXIT PROGRAM.
       END PROGRAM PB5181OK.
      *>--- test
      *> id: pb5181-false-value-figurative-equal-2002
      *> rules: [SR-13.18.63.3-27]
      *> portable: unverified
      *>---
      *> kb/Work PB5181 - the sibling of the THROUGH screen, through the same
      *> value reader. §2023:13.18.63.3 SR27 (cite.py --check OK): "The value of
      *> literal-4 shall not be equal to the value of any occurrence of
      *> literal-2." A figurative constant has a value (the fill character of
      *> its kind, repeated to the associated operand's size, §2023:8.3.3.6.4
      *> GR2), so WHEN SET TO FALSE IS " " beside VALUE SPACE names a value for
      *> which the condition-name is TRUE, and "M" falls inside LOW-VALUE THRU
      *> HIGH-VALUE: both refused from 2002, where the phrase exists.
      *> Fails if: the program compiles at 2002, 2014 or 2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5181FV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X VALUE "M".
           88 C1 VALUE SPACE WHEN SET TO FALSE IS " ".
           88 C2 VALUE LOW-VALUE THRU HIGH-VALUE
               WHEN SET TO FALSE IS "M".
           88 C3 VALUE SPACE WHEN SET TO FALSE IS "Q".
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
      *>--- test
      *> id: l1_value_thru_through_equivalent_85
      *> rules: [SR-13.18.63.3-28, 1985-SR-VI.5.15.3-1]
      *> accept: [85]
      *>---
      *> ISO §2023:13.18.63.3 SR28 — "The words THROUGH and THRU are
      *> equivalent." — THE EDITION-FLOOR COPY, compiled at --std 85.
      *>
      *> The condition-name range is a FORMAT 3 construct present in
      *> every edition this row claims (85/2002/2014/2023) and the
      *> production carries no version predicate, so THROUGH and THRU
      *> must be interchangeable at the FLOOR as well as at the
      *> default edition. This copy is what goes red if either word is
      *> ever edition-gated to 2002+;
      *> 2023/l1_value_thru_through_equivalent is what goes red if the
      *> equivalence itself drifts.
      *>
      *> DERIVED EXPECTATIONS — from the rule text, not from a run.
      *> §2023:13.18.63.4 GR18 sends the range to §2023:14.7.8, whose GR1
      *> makes a numeric range include "literal-1, literal-2, and all
      *> algebraic values between literal-1 and literal-2"; §2023:8.8.4.5.3
      *> GR1 tests the conditional variable "within the specified range
      *> or ranges, including the end values" and GR3 makes the test
      *> true when one of the values equals the variable. §2023:13.18.63.3
      *> SR26 a) requires literal-2 < literal-3, which 1 < 5, 1 < 2 and
      *> 8 < 9 satisfy. Position p of each image is the verdict for
      *> CV = p - 1, so with CV walking 0 … 9:
      *>   RANGE  1 THRU 5 is true at 1,2,3,4,5 (ENDS INCLUDED) and
      *>          false at 0 and at 6 … 9  =>  FTTTTTFFFF
      *>   LIST   two ranges in one clause, 1 THRU 2 and 8 THRU 9, is
      *>          true at 1,2,8,9 and false elsewhere  =>  FTTFFFFFTT
      *> ⛔ Each line PRINTS the shared image, so the equality cannot
      *> pass VACUOUSLY — two always-false condition-names would agree
      *> on "FFFFFFFFFF", which is not the derived image.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1VTH85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CV PIC 9 VALUE 0.
           88  CV-THRU     VALUE 1 THRU 5.
           88  CV-THROUGH  VALUE 1 THROUGH 5.
       01  DV PIC 9 VALUE 0.
           88  DV-THRU     VALUE 1 THRU 2 8 THRU 9.
           88  DV-THROUGH  VALUE 1 THROUGH 2 8 THROUGH 9.
       01  S-THRU     PIC X(10) VALUE SPACES.
       01  S-THROUGH  PIC X(10) VALUE SPACES.
       01  L-THRU     PIC X(10) VALUE SPACES.
       01  L-THROUGH  PIC X(10) VALUE SPACES.
       01  I  PIC 99 VALUE 0.
       01  P  PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM VARYING I FROM 0 BY 1 UNTIL I > 9
               COMPUTE P = I + 1
               MOVE I TO CV
               MOVE I TO DV
               MOVE "F" TO S-THRU(P:1)
               MOVE "F" TO S-THROUGH(P:1)
               MOVE "F" TO L-THRU(P:1)
               MOVE "F" TO L-THROUGH(P:1)
               IF CV-THRU
                   MOVE "T" TO S-THRU(P:1)
               END-IF
               IF CV-THROUGH
                   MOVE "T" TO S-THROUGH(P:1)
               END-IF
               IF DV-THRU
                   MOVE "T" TO L-THRU(P:1)
               END-IF
               IF DV-THROUGH
                   MOVE "T" TO L-THROUGH(P:1)
               END-IF
           END-PERFORM
           IF S-THRU = S-THROUGH
               DISPLAY "SR28-RANGE=OK " S-THRU
           ELSE
               DISPLAY "SR28-RANGE=BAD " S-THRU " " S-THROUGH
           END-IF
           IF L-THRU = L-THROUGH
               DISPLAY "SR28-LIST=OK " L-THRU
           ELSE
               DISPLAY "SR28-LIST=BAD " L-THRU " " L-THROUGH
           END-IF
           EXIT PROGRAM.
       END PROGRAM L1VTH85.
      *>--- test
      *> id: pb3567_value_signed_float_literal_signed_subject
      *> rules: [SR-13.18.63.3-3]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB3567, review round 1 (R1-1) - the over-rejection
      *> guard for pb3567-value-plus-float-literal-unsigned-subject.
      *> ISO 1989:2023 8.3.3.3.3 2) - "If the significand is signed,
      *> the floating-point numeric literal is considered to be
      *> signed" - and 13.18.63.3 SR3: a SIGNED subject takes a
      *> floating-point literal written with either sign, and the
      *> literal keeps its exact value (8.3.3.3.3 GR5: the significand
      *> times ten raised to the exponent). An UNSIGNED floating-point
      *> literal takes an unsigned subject.
      *>   SP S9(4)V9 VALUE +1.5E+0  -> 1.5    SN S9(4)V9 VALUE -1.5E+0 -> -1.5
      *>   SZ S9(4)   VALUE +0.0E+0  -> 0      UQ 9(4)V9  VALUE 1.5E+0  -> 1.5
      *> The values are read back through comparisons, which are
      *> edition-independent, never through the DISPLAY image of a
      *> signed item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3567SIGNEDF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SP PIC S9(4)V9 VALUE +1.5E+0.
       01 SN PIC S9(4)V9 VALUE -1.5E+0.
       01 SZ PIC S9(4) VALUE +0.0E+0.
       01 UQ PIC 9(4)V9 VALUE 1.5E+0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF SP = 1.5
               DISPLAY "SP IS PLUS ONE AND A HALF"
           ELSE
               DISPLAY "SP WRONG"
           END-IF
           IF SN = -1.5
               DISPLAY "SN IS MINUS ONE AND A HALF"
           ELSE
               DISPLAY "SN WRONG"
           END-IF
           IF SZ = 0
               DISPLAY "SZ IS ZERO"
           ELSE
               DISPLAY "SZ WRONG"
           END-IF
           IF UQ = 1.5
               DISPLAY "UQ IS ONE AND A HALF"
           ELSE
               DISPLAY "UQ WRONG"
           END-IF
           GOBACK.
       END PROGRAM PB3567SIGNEDF.
      *>--- test
      *> id: pb3567_value_signed_literal_signed_subject
      *> rules: [SR-13.18.63.3-3]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB3567 - the over-rejection guard for the SR3 sign
      *> screen of pb3567-value-plus-literal-unsigned-subject.
      *> ISO 1989:2023 13.18.63.3 SR3 - "If a signed numeric literal
      *> is specified, the subject of the entry shall be either a
      *> signed numeric data item or a numeric-edited data item with a
      *> representation of a sign": a SIGNED subject takes a literal
      *> written with either sign, and an UNSIGNED literal takes any
      *> subject. Every item below compiles at every edition, and
      *> each holds its literal's value (8.3.3.3.2 SR2: the sign is
      *> part of the literal; an unsigned literal is nonnegative):
      *>   SP S9(4) VALUE +5   -> 5     SN S9(4) VALUE -5   -> -5
      *>   SZ S9(4) VALUE +0   -> 0     UQ 9(4)  VALUE 5    -> 5
      *> (UQ writes no sign, so it is never refused.) The values are
      *> read back through comparisons, which are edition-independent,
      *> never through the DISPLAY image of a signed item (a signed
      *> item's stored sign form is implementor-defined).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3567SIGNED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SP PIC S9(4) VALUE +5.
       01 SN PIC S9(4) VALUE -5.
       01 SZ PIC S9(4) VALUE +0.
       01 UQ PIC 9(4) VALUE 5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF SP = 5
               DISPLAY "SP IS PLUS FIVE"
           ELSE
               DISPLAY "SP WRONG"
           END-IF
           IF SN = -5
               DISPLAY "SN IS MINUS FIVE"
           ELSE
               DISPLAY "SN WRONG"
           END-IF
           IF SZ = 0
               DISPLAY "SZ IS ZERO"
           ELSE
               DISPLAY "SZ WRONG"
           END-IF
           IF UQ = 5
               DISPLAY "UQ IS FIVE"
           ELSE
               DISPLAY "UQ WRONG"
           END-IF
           EXIT PROGRAM.
       END PROGRAM PB3567SIGNED.
      *>--- test
      *> id: pb5577-valid-and-invalid
      *> rules: [SR-13.18.63.3-37]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.63.3 SR37 (ISO/IEC 1989:2002 §13.16.61.2 SR27):
      *> "The VALID phrase and the INVALID phrase shall not both be
      *> specified for the same conditional variable." Two
      *> content-validation entries of one item, one VALID and one
      *> INVALID, are refused by name, COBOL9446 (kb/Work PB5577 stage S3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577VI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 QTY-REC.
          05 QTY      PIC 99.
             88 VALUES 1 THRU 50 VALID.
             88 VALUE 13 INVALID.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE"
           STOP RUN.
      *>--- test
      *> id: pb5577-content-entry-descending
      *> rules: [SR-13.18.63.3-38, SR-13.18.63.3-36]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.63.3 SR38a: "when literal-6 is of a class other
      *> than alphanumeric or national, the value of literal-5 shall be
      *> less than the value of literal-6." A content-validation entry
      *> written VALUES 50 THRU 1 VALID is refused, as the same range of
      *> a condition-name entry is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577CD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 QTY-REC.
          05 QTY      PIC 99.
             88 VALUES 50 THRU 1 VALID.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE"
           STOP RUN.
