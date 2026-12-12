      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1128_inspect_signed_sign_retained
      *> rules: [GR-14.9.22.4-4]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6842: NOT PORTABLE. The test observes a negative zero, the sign INSPECT retains. A signed item's
      *> operational sign is the implementor's ("the implementor will define the position and representation of the
      *> operational sign", §1985:VI.5.12.4 GR4), and an edited view of a zero shows the value, not the retained sign, so
      *> no portable program observes the expected lines.
      *>
      *> kb/Work PB1128 - ISO 14.9.22.4 GR4 d): "If identifier-1 is a signed numeric item, the original value of the
      *>   sign is retained upon completion of the INSPECT statement."  (cite.py --check 14.9.22.4 -> OK 4) d))
      *> A signed numeric identifier-1 whose digits are all replaced by zeros keeps its NEGATIVE sign: the item
      *> holds a negative zero. A value carrier (a native integer) has no negative zero, so a store that re-encodes
      *> the replaced digits from a VALUE turns "005-" into "000+" and fails this program.
      *> S1 - SIGN TRAILING SEPARATE holding -5: REPLACING ALL "5" BY "0" => digits 000, sign "-" retained => 000-.
      *> S2 - SIGN LEADING SEPARATE holding -5, the same replacement => -000.
      *> S3 - a POSITIVE item keeps its positive sign: +5 => 000+ (the sign is the original's, not the digits').
      *> S4 - a negative item whose result is non-zero keeps the sign: -57, REPLACING ALL "5" BY "1" => 017-.
      *> S5 - the default overpunched sign. The code of an overpunch is implementor-defined (13.18.52.4 GR4 leaves the
      *>      representation of the operational sign to the implementor); this compiler's is the EBCDIC-style zone,
      *>      "}" for a negative zero and "{" for a positive one, observed through the alphanumeric redefinition.
      *>      -5 with its 5 replaced by 0 stays NEGATIVE: 00}.
      *>
      *>   S1=000-
      *>   S2=-000
      *>   S3=000+
      *>   S4=017-
      *>   S5=00}
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1128SGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC S9(3) SIGN TRAILING SEPARATE VALUE -5.
       01 N2 PIC S9(3) SIGN LEADING SEPARATE VALUE -5.
       01 N3 PIC S9(3) SIGN TRAILING SEPARATE VALUE 5.
       01 N4 PIC S9(3) SIGN TRAILING SEPARATE VALUE -57.
       01 N5 PIC S9(3) VALUE -5.
       01 N5X REDEFINES N5 PIC X(3).
       PROCEDURE DIVISION.
       PB4305-LEAD.
           INSPECT N1 REPLACING ALL "5" BY "0"
           DISPLAY "S1=" N1
           INSPECT N2 REPLACING ALL "5" BY "0"
           DISPLAY "S2=" N2
           INSPECT N3 REPLACING ALL "5" BY "0"
           DISPLAY "S3=" N3
           INSPECT N4 REPLACING ALL "5" BY "1"
           DISPLAY "S4=" N4
           INSPECT N5 REPLACING ALL "5" BY "0"
           DISPLAY "S5=" N5X
           EXIT PROGRAM.
       END PROGRAM PB1128SGN.
      *>--- test
      *> id: pb5184_replacing_function_once
      *> rules: [GR-14.9.22.4-6]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5184 - a function-identifier in the REPLACING half of a format 3 INSPECT is evaluated once, as the first
      *> operation, before the TALLYING half stores its counter.
      *>
      *> §2023:14.9.22.4 GR6 (checked with scripts/spec/cite.py --check): "Item identification for any identifier is done
      *> only once as the first operation in the execution of the INSPECT statement" (§1985:VI.6.18.4 GR5, checked: "If
      *> any identifier is subscripted or is a function-identifier, the subscript or function-identifier is evaluated only
      *> once as the first operation in the execution of the INSPECT statement").  §2023:14.6.4 step 2 puts function
      *> evaluation, and step 4 subscript evaluation, inside item identification.
      *>
      *> L1: D4 = "XAXB", I = 1, LIT = "abb".  The pattern FUNCTION UPPER-CASE (LIT (I)) is identified first with I = 1:
      *>     LIT (1) = "a", so the pattern is "A".  TALLYING I FOR ALL "X" adds 2: I = 3.  REPLACING ALL "A" BY "Z"
      *>     turns the A of XAXB into Z: "XZXB".  (Evaluated after the tally, LIT (3) = "b" gives the pattern "B": "XAXZ".)
      *> L2: the same for the REPLACEMENT operand: D4 = "XAXB", I = 1.  REPLACING ALL "X" BY FUNCTION UPPER-CASE (LIT (I))
      *>     identifies LIT (1) = "a" first, so the replacement is "A": "AAAB", with I = 3 from the tally.  (Evaluated after
      *>     the tally the replacement would be "B": "BABB".)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5184FN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D4  PIC X(4).
       01  I   PIC 9.
       01  LIT-TABLE.
           05  LIT PIC X OCCURS 3 TIMES.
       01  I-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "abb" TO LIT-TABLE.
           MOVE "XAXB" TO D4.
           MOVE 1 TO I.
           INSPECT D4 TALLYING I FOR ALL "X"
               REPLACING ALL FUNCTION UPPER-CASE (LIT (I)) BY "Z".
           MOVE I TO I-E
           DISPLAY "PATTERN " I-E " " D4.
           MOVE "XAXB" TO D4.
           MOVE 1 TO I.
           INSPECT D4 TALLYING I FOR ALL "X"
               REPLACING ALL "X" BY FUNCTION UPPER-CASE (LIT (I)).
           MOVE I TO I-E
           DISPLAY "REPLACEMENT " I-E " " D4.
           EXIT PROGRAM.
       END PROGRAM PB5184FN.
      *>--- test
      *> id: pb4115_inspect_function_evaluated_once
      *> rules: [GR-14.9.22.4-6, GR-8.4.3.2.4-1]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB4115. An INSPECT TALLYING whose function-identifier
      *> operand takes an argument a counter of the same statement
      *> occupies. The function's value is a temporary data item fixed
      *> when the function is referenced, and INSPECT references each
      *> identifier once:
      *>   cite.py --check "§2023:8.4.3.2.4 GR1" "A function-identifier
      *>   references a temporary data item whose value is determined
      *>   when the function is referenced at runtime" -> OK 1)
      *>   cite.py --check "§2023:14.9.22.4 GR6" "Item identification
      *>   for any identifier is done only once as the first operation
      *>   in the execution of the INSPECT statement" -> OK 6)
      *> No counter can occupy that temporary item, so the overlap of
      *> GR13 (docs/CONFORMANCE.md D-INS1, which re-reads a DATA ITEM a
      *> counter may overlap) never reaches a function: a later operand
      *> sees the value the function had when the statement began.
      *> GnuCOBOL 3.2 (measured) agrees on F1 and D2 but evaluates an
      *> operand's function when its phrase runs, after the counters
      *> before it stored (F2 2X, F3 3B). The standard controls here:
      *> GR13's overlap needs the operand to occupy the counter's
      *> storage, and a temporary item never does.
      *> EXPECTED:
      *>   F1  identifier-1 FUNCTION UPPER-CASE(G), T inside G, G =
      *>       "0A1A1A": T FOR ALL "A" counts 3 -> T=3; T FOR ALL "3"
      *>       scans the same image "0A1A1A", no "3" -> T=3 [3A1A1A]
      *>       (re-evaluating the function after the store counts
      *>       the "3" of "3A1A1A": 4A1A1A)
      *>   F2  pattern FUNCTION UPPER-CASE(Q), QT inside Q, Q = "0X",
      *>       S2 = "B1X": QT FOR ALL "B" -> QT=1; the pattern is
      *>       "0X", absent -> QT=1                             [1X]
      *>       (re-evaluated it is "1X", present: 2X)
      *>   F3  delimiter: R = "0B", RT inside R, S = "1B2B3B": RT FOR
      *>       ALL "B" -> RT=3; RT FOR ALL "3" BEFORE INITIAL
      *>       FUNCTION UPPER-CASE(R): "0B" is absent, so the region
      *>       is the whole image and holds one "3" -> RT=4    [4B]
      *>       (re-evaluated it is "3B", the region "1B2B": 3B)
      *>   D2  control, the D-INS1 data-item arm still re-reads:
      *>       INSPECT G with T inside G, G = "0A1A1A": T=3, then the
      *>       "3" in T itself is counted -> T=4            [4A1A1A]
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4115-INSPECT-FN-ONCE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 T  PIC 9 VALUE 0.
          05 GA PIC X(5) VALUE "A1A1A".
       01 Q.
          05 QT PIC 9 VALUE 0.
          05 QP PIC X VALUE "X".
       01 R.
          05 RT PIC 9 VALUE 0.
          05 RP PIC X VALUE "B".
       01 S  PIC X(6) VALUE "1B2B3B".
       01 S2 PIC X(3) VALUE "B1X".
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT FUNCTION UPPER-CASE(G) TALLYING T FOR ALL "A"
               T FOR ALL "3"
           DISPLAY "F1 " G
           INSPECT S2 TALLYING QT FOR ALL "B"
               QT FOR ALL FUNCTION UPPER-CASE(Q)
           DISPLAY "F2 " Q
           INSPECT S TALLYING RT FOR ALL "B"
               RT FOR ALL "3" BEFORE INITIAL FUNCTION UPPER-CASE(R)
           DISPLAY "F3 " R
           MOVE "0A1A1A" TO G
           INSPECT G TALLYING T FOR ALL "A" T FOR ALL "3"
           DISPLAY "D2 " G
           EXIT PROGRAM.
       END PROGRAM PB4115-INSPECT-FN-ONCE.
      *>--- test
      *> id: l1c14_inspect_backward_after
      *> rules: [GR-14.9.22.4-8, GR-14.9.22.4-9]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.22.4 GR9c.1. — INSPECT BACKWARD with AFTER; GR8 back
      *> GR9c1 "from the character position immediately to the left of
      *>   the leftmost character position of the first occurrence of
      *>   literal-2" -> OK  §2023:14.9.22.4 GR9  (General rules)
      *> GR9c "is never eligible to participate in the comparison
      *>   operation" -> OK  §2023:14.9.22.4 GR9  (General rules)
      *> GR8a "The operands of the TALLYING or REPLACING phrase are
      *>   considered in the order they are specified"
      *>   -> OK  §2023:14.9.22.4 GR8  (General rules) ("or, if BACKWARD is
      *>   specified, the rightmost character position"; 8c "immediately
      *>   to the left of the leftmost character position that
      *>   participated in the match"; NOTE 2 matching is left-to-right)
      *> GR8a3 "If the FIRST adjective applies to literal-1 and
      *>   literal-1 is the first occurrence"
      *>   -> OK  §2023:14.9.22.4 GR8  (General rules)
      *> GR17d "the leftmost occurrence of literal-1, or, if BACKWARD is
      *>   specified, the rightmost occurrence of literal-1"
      *>   -> OK  §2023:14.9.22.4 GR17  (General rules)
      *> BACKWARD is COBOL-2023 syntax, hence this 2023 golden.
      *> Derivations over T = "A12C21D12EF" (positions 1..11):
      *> K1 CHARACTERS AFTER "12": scanning from the right the first
      *>    "12" is at 8..9; region = left of its LEFTMOST char, 1..7
      *>    -> 07 (a forward scan would give 08).
      *> K2 CHARACTERS AFTER "C": C at 4 -> region 1..3 -> 03.
      *> K3 CHARACTERS AFTER "Z": never eligible -> 00.
      *> K4 ALL "12", no phrase: matching is left-to-right (NOTE 2), so
      *>    "21" at 5..6 is no match; "12" at 8..9 and 2..3 -> 02.
      *> K5 "ABABABXY" FIRST "AB" BY "**": the rightmost "AB" (5..6)
      *>    -> ABAB**XY.
      *> K6 "AAA" ALL "AA" BY "XY" (1-based positions): NOTE 2 compares
      *>    each literal LEFT-to-right from the current position, so at
      *>    3 "AA" cannot fit and at 2 it matches (2..3); 8c resumes
      *>    one position left of the match's leftmost character, at 1,
      *>    where "AA" (1..2) matches again; both read the original and
      *>    the later write wins position 2 -> XYY (forward gives XYA).
      *>    kb/Work PB1152 - the pattern-reversing scan gave AXY.
      *> K7 "ABCABC" ALL "A" BY "X" AFTER "B": first "B" from the
      *>    right is at 5 -> region 1..4 -> XBCXBC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C14D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(11) VALUE "A12C21D12EF".
       01 W3 PIC X(3).
       01 W6 PIC X(6).
       01 W8 PIC X(8).
       01 N PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT BACKWARD T TALLYING N
               FOR CHARACTERS AFTER INITIAL "12".
           DISPLAY "K1=" N.
           MOVE 0 TO N.
           INSPECT BACKWARD T TALLYING N
               FOR CHARACTERS AFTER INITIAL "C".
           DISPLAY "K2=" N.
           MOVE 0 TO N.
           INSPECT BACKWARD T TALLYING N
               FOR CHARACTERS AFTER INITIAL "Z".
           DISPLAY "K3=" N.
           MOVE 0 TO N.
           INSPECT BACKWARD T TALLYING N FOR ALL "12".
           DISPLAY "K4=" N.
           MOVE "ABABABXY" TO W8.
           INSPECT BACKWARD W8 REPLACING FIRST "AB" BY "**".
           DISPLAY "K5=" W8.
           MOVE "AAA" TO W3.
           INSPECT BACKWARD W3 REPLACING ALL "AA" BY "XY".
           DISPLAY "K6=" W3.
           MOVE "ABCABC" TO W6.
           INSPECT BACKWARD W6 REPLACING ALL "A" BY "X"
               AFTER INITIAL "B".
           DISPLAY "K7=" W6.
           GOBACK.
       END PROGRAM L1C14D.
      *>--- test
      *> id: l1p5_inspect_before_regions
      *> rules: [GR-14.9.22.4-9]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.22.4 GR9 a) b) — INSPECT eligibility regions: no
      *> phrase, a zero-length identifier-4, and the BEFORE phrase.
      *> Derivations (spec text is the oracle):
      *> GR9a "If neither the BEFORE nor AFTER phrase is specified or
      *>   identifier-4 references a zero-length item" the operand
      *>   participates over the whole item, first eligible at the
      *>   leftmost (BACKWARD: rightmost) character position.
      *>   R1  "ABCDE" CHARACTERS, no phrase                    -> 05
      *>   R2  same, BEFORE INITIAL DZ where DZ is a DYNAMIC LENGTH
      *>       item at length zero (8.5.4 item 4)               -> 05
      *>   R3  same, AFTER INITIAL DZ: GR9a governs, not GR9c's
      *>       "never eligible"                                 -> 05
      *> GR9b BEFORE: eligible "up to, but not including, the first
      *>   occurrence encountered of literal-2", that position fixed
      *>   "before the first cycle"; no occurrence -> "as though the
      *>   BEFORE phrase had not been specified"; an ineligible
      *>   operand "is considered not to match".
      *>   R4  "ABCXDXE" CHARACTERS BEFORE "X": first X at 4    -> 03
      *>   R5  same, BEFORE "Z": no Z, the whole 7 characters   -> 07
      *>   R6  "AAXA" REPLACING ALL "A" BY "X" BEFORE "X": the first
      *>       X is at 3, fixed before position 1 is replaced, so the
      *>       region stays 1-2                             -> "XXXA"
      *>   R7  "AAXAA" NA FOR ALL "A" BEFORE "X", NB FOR ALL "A": NA
      *>       takes 1-2; at 4-5 NA's operand is ineligible, so NB
      *>       takes them                                    -> 02 02
      *>   R8  NOTE 1 of GR3: BACKWARD "A12C21D12EF" CHARACTERS
      *>       BEFORE "12": first eligible at 11, first "12" met from
      *>       the right is 8-9, region 10-11                   -> 02
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1P5RGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DZ    PIC X DYNAMIC LENGTH LIMIT IS 5.
       01 N     PIC 99.
       01 NA    PIC 99.
       01 NB    PIC 99.
       01 X1    PIC X(5)  VALUE "ABCDE".
       01 X2    PIC X(7)  VALUE "ABCXDXE".
       01 X3    PIC X(4)  VALUE "AAXA".
       01 X4    PIC X(5)  VALUE "AAXAA".
       01 X5    PIC X(11) VALUE "A12C21D12EF".
       PROCEDURE DIVISION.
       MAIN.
           MOVE 0 TO N.
           INSPECT X1 TALLYING N FOR CHARACTERS.
           DISPLAY "R1=" N.
           MOVE "" TO DZ.
           MOVE 0 TO N.
           INSPECT X1 TALLYING N FOR CHARACTERS BEFORE INITIAL DZ.
           DISPLAY "R2=" N.
           MOVE 0 TO N.
           INSPECT X1 TALLYING N FOR CHARACTERS AFTER INITIAL DZ.
           DISPLAY "R3=" N.
           MOVE 0 TO N.
           INSPECT X2 TALLYING N FOR CHARACTERS BEFORE INITIAL "X".
           DISPLAY "R4=" N.
           MOVE 0 TO N.
           INSPECT X2 TALLYING N FOR CHARACTERS BEFORE INITIAL "Z".
           DISPLAY "R5=" N.
           INSPECT X3 REPLACING ALL "A" BY "X" BEFORE INITIAL "X".
           DISPLAY "R6=[" X3 "]".
           MOVE 0 TO NA.
           MOVE 0 TO NB.
           INSPECT X4 TALLYING NA FOR ALL "A" BEFORE INITIAL "X"
                               NB FOR ALL "A".
           DISPLAY "R7=" NA " " NB.
           MOVE 0 TO N.
           INSPECT BACKWARD X5 TALLYING N
               FOR CHARACTERS BEFORE INITIAL "12".
           DISPLAY "R8=" N.
           GOBACK.
       END PROGRAM L1P5RGN.
      *>--- test
      *> id: pb5120_before_after_intersection
      *> rules: [GR-14.9.22.4-9]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5120 - an INSPECT operand with BOTH a BEFORE and an AFTER phrase: where its BEFORE delimiter
      *> is looked for.
      *>
      *> §1985:VI.6.18.4 GR8 (cite.py --check) b: BEFORE "participates only in those comparison cycles which
      *> involve that portion of the content of the data item referenced by identifier-1 from its leftmost
      *> character position" up to the first occurrence of literal-2; c: AFTER from the position right of the
      *> first occurrence of its own literal-2. The operand participates where the two portions intersect (the
      *> 2002 text and the 2014 FCD print the same words): the .out file, 85/2002/2014.
      *> §2023:14.9.22.4 GR9 b: "the first character position that is eligible to participate up to, but not
      *> including, the first occurrence encountered of literal-2", so from 2023 the BEFORE delimiter is looked
      *> for from the AFTER-derived position: the .2023.out file.
      *>
      *> Derivation (positions from 0).
      *>  AYAAXAA, AFTER "X" BEFORE "Y": X at 4 gives AFTER [5,7); Y at 1.
      *>    1985: BEFORE [0,1), the intersection is empty: 0, unchanged.
      *>    2023: no Y from 5, so as if no BEFORE: [5,7): 2, AYAAXZZ.
      *>  AYXAAYA: X at 2 gives [3,7); Y at 1 (1985: empty, 0); 2023: Y from 3 is at 5: [3,5), 2.
      *>  AXAAYAA: X at 1 gives [2,7); Y at 4 either way: [2,4) at every edition, 2.
      *>  BXAYBZ, CHARACTERS AFTER "A" BEFORE "B": A at 2 gives [3,6); B at 0 (1985: empty, 0, BXAYBZ);
      *>    2023: B from 3 is at 4: [3,4), 1, BXA*BZ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5120BA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D7  PIC X(7).
       01  D6  PIC X(6).
       01  C1  PIC 99.
       01  C1-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AYAAXAA" TO D7.
           MOVE ZERO TO C1.
           INSPECT D7 TALLYING C1 FOR ALL "A"
               AFTER INITIAL "X" BEFORE INITIAL "Y".
           MOVE C1 TO C1-E
           DISPLAY "CROSSED " C1-E.
           MOVE ZERO TO C1.
           INSPECT D7 TALLYING C1 FOR ALL "A"
               BEFORE INITIAL "Y" AFTER INITIAL "X".
           MOVE C1 TO C1-E
           DISPLAY "CROSSED-BA " C1-E.
           INSPECT D7 REPLACING ALL "A" BY "Z"
               AFTER INITIAL "X" BEFORE INITIAL "Y".
           DISPLAY "REPLACED " D7.
           MOVE "AYAAXAA" TO D7.
           INSPECT D7 CONVERTING "A" TO "Z"
               AFTER INITIAL "X" BEFORE INITIAL "Y".
           DISPLAY "CONVERTED " D7.
           MOVE "AYXAAYA" TO D7.
           MOVE ZERO TO C1.
           INSPECT D7 TALLYING C1 FOR ALL "A"
               AFTER INITIAL "X" BEFORE INITIAL "Y".
           MOVE C1 TO C1-E
           DISPLAY "REPEATED " C1-E.
           MOVE "AXAAYAA" TO D7.
           MOVE ZERO TO C1.
           INSPECT D7 TALLYING C1 FOR ALL "A"
               AFTER INITIAL "X" BEFORE INITIAL "Y".
           MOVE C1 TO C1-E
           DISPLAY "ORDERED " C1-E.
           MOVE "BXAYBZ" TO D6.
           MOVE ZERO TO C1.
           INSPECT D6 TALLYING C1 FOR CHARACTERS
               AFTER INITIAL "A" BEFORE INITIAL "B".
           MOVE C1 TO C1-E
           DISPLAY "CHARACTERS " C1-E.
           INSPECT D6 REPLACING CHARACTERS BY "*"
               AFTER INITIAL "A" BEFORE INITIAL "B".
           DISPLAY "CHARS-REPLACED " D6.
           EXIT PROGRAM.
       END PROGRAM PB5120BA.
      *>--- test
      *> id: pb3665-inspect-identifier1-integer-function
      *> rules: [SR-14.9.22.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB3665 (review round 1, R1-1) - ISO 14.9.22.3 SR1: "Identifier-1 shall reference either an
      *> alphanumeric or national group item or an elementary item described implicitly or explicitly as usage
      *> display or national." A Format 1 (TALLYING only) INSPECT admits a function-identifier as identifier-1
      *> (8.4.3.1.2), the data item its 15.2 type describes (8.4.3.2.1), and 15.2 5) states no usage for an integer
      *> function, so FUNCTION INTEGER(N) is not described as usage display or national. The statement compiled
      *> clean and tallied the digits of the value. Same sentence, same reader as identifier-3 ... identifier-n
      *> (pb3665-inspect-integer-function-operand). Unchanged at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3665I1I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 7.
       01 T PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           INSPECT FUNCTION INTEGER(N) TALLYING T FOR ALL "7"
           STOP RUN.
      *>--- test
      *> id: pb3665-inspect-identifier1-length-function
      *> rules: [SR-14.9.22.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB3665 (review round 1, R1-1) - the folded FUNCTION LENGTH as INSPECT identifier-1. It is a
      *> function-identifier (8.4.3.2.1) of an integer function, to which 15.2 5) gives no usage, so ISO 14.9.22.3
      *> SR1 ("an elementary item described implicitly or explicitly as usage display or national") refuses it as it
      *> refuses FUNCTION INTEGER (pb3665-inspect-identifier1-integer-function); the fold to a literal must not change
      *> the answer. Unchanged at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3665I1L.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 G-A PIC X(3).
          05 G-B PIC X(4).
       01 T PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           INSPECT FUNCTION LENGTH(G) TALLYING T FOR ALL "7"
           STOP RUN.
      *>--- test
      *> id: pb3665_inspect_function_usage_controls
      *> rules: [SR-14.9.22.3-2]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB3665 - THE POSITIVE CONTROL for the pb3665-inspect-*-function-operand refusals. ISO 14.9.22.3 SR2:
      *> "Identifier-3, ..., identifier-n shall reference an elementary item described implicitly or explicitly as
      *> usage display or national." ISO 15.2 1): "Alphanumeric functions have an implicit usage display", so an
      *> alphanumeric function-identifier is admitted at every identifier-n position:
      *>   L1 TALLYING FOR ALL FUNCTION UPPER-CASE("b"): S = "abBcb" holds one "B": T = 1.
      *>   L2 REPLACING ALL FUNCTION UPPER-CASE("b") BY FUNCTION LOWER-CASE("X"): the one "B" becomes "x":
      *>      S = "abxcb".
      *>   L3 CONVERTING FUNCTION LOWER-CASE("abc") TO FUNCTION UPPER-CASE("xyz"): a -> X, b -> Y, c -> Z:
      *>      S = "XYxZY".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3665IC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(5) VALUE "abBcb".
       01 T PIC 9(4) VALUE 0.
       01  T-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           INSPECT S TALLYING T FOR ALL FUNCTION UPPER-CASE("b").
           MOVE T TO T-E
           DISPLAY "L1 [" T-E "]".
           INSPECT S REPLACING ALL FUNCTION UPPER-CASE("b")
               BY FUNCTION LOWER-CASE("X").
           DISPLAY "L2 [" S "]".
           INSPECT S CONVERTING FUNCTION LOWER-CASE("abc")
               TO FUNCTION UPPER-CASE("xyz").
           DISPLAY "L3 [" S "]".
           EXIT PROGRAM.
       END PROGRAM PB3665IC.
      *>--- test
      *> id: pb5646-inspect-national-group-operand
      *> rules: [SR-14.9.22.3-2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> ISO 14.9.22.3 SR2 (identifier-3 shall reference an elementary
      *> item of usage national) with 13.18.29.4 GR2b: a national group
      *> is treated as an elementary national item, so it is a legal
      *> TALLYING operand. X holds ABCABC; ALL NA (ABC) tallies 2, ALL NG
      *> (ABCABC) tallies 1 (14.9.22.4 GR12 a), total 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5646D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NG GROUP-USAGE NATIONAL.
          05 NA PIC N(3) VALUE N"ABC".
          05 NB PIC N(3) VALUE N"ABC".
       01 X PIC N(6) VALUE N"ABCABC".
       01 C1 PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT X TALLYING C1 FOR ALL NA.
           INSPECT X TALLYING C1 FOR ALL NG.
           DISPLAY C1.
           GOBACK.
       END PROGRAM PB5646D.
      *>--- test
      *> id: pb5735-inspect-national-group-every-operand-position
      *> rules: [SR-14.9.22.3-2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5735 - §2023:14.9.22.3 SR2: "Identifier-3, ... ,
      *>   identifier-n shall reference an elementary item described
      *>   implicitly or explicitly as usage display or national"
      *>   (§2002:14.8.21.2 SR2 likewise) and §2023:13.18.29.4 GR2b: "a
      *>   national group is treated as though it were an elementary data
      *>   item of usage national" (§2002:13.16.27.3 GR2b). So a GROUP-USAGE
      *>   NATIONAL group is a legal identifier-3 ... identifier-n in
      *>   every position: the REPLACING pattern and replacement
      *>   (ALL FROMG BY TOG: AB becomes XY), the CONVERTING pair (A to X,
      *>   B to Y), a BEFORE delimiter (CHARACTERS BEFORE INITIAL STOPG:
      *>   ABCABC has 2 characters before the first C) and an AFTER
      *>   delimiter (FIRST N"B" BY N"Q" AFTER INITIAL FROMG: the first B
      *>   after the first AB, in CABC, is the fifth character).
      *>   Expected: XYCXYC, XYCXYC, 02, ABCAQC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5735E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC N(6) VALUE N"ABCABC".
       01 Y PIC N(6) VALUE N"ABCABC".
       01 Z PIC N(6) VALUE N"ABCABC".
       01 FROMG GROUP-USAGE NATIONAL.
          05 F1 PIC N VALUE N"A".
          05 F2 PIC N VALUE N"B".
       01 TOG GROUP-USAGE NATIONAL.
          05 T1 PIC N VALUE N"X".
          05 T2 PIC N VALUE N"Y".
       01 STOPG GROUP-USAGE NATIONAL.
          05 S1 PIC N VALUE N"C".
       01 C1 PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT X REPLACING ALL FROMG BY TOG
           DISPLAY FUNCTION DISPLAY-OF (X)
           INSPECT Y CONVERTING FROMG TO TOG
           DISPLAY FUNCTION DISPLAY-OF (Y)
           INSPECT Z TALLYING C1 FOR CHARACTERS BEFORE INITIAL STOPG
           DISPLAY C1
           INSPECT Z REPLACING FIRST N"B" BY N"Q" AFTER INITIAL FROMG
           DISPLAY FUNCTION DISPLAY-OF (Z)
           GOBACK.
       END PROGRAM PB5735E.
      *>--- test
      *> id: pb3233-inspect-figurative-literal1-size
      *> rules: [SR-14.9.22.3-3, SR-14.9.22.3-6]
      *> portable: unverified
      *>---
      *> kb/Work PB3233 - ISO 14.9.22.3 SR6: literal-1 and literal-3
      *> "shall be the same size except when literal-3 is a
      *> figurative constant". SPACE as literal-1 is "an implicit one
      *> character data item" (SR3), and "QR" is two characters.
      *> It compiled clean and left X unchanged.
      *> Expected: COBOL0846 at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEG3233R1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(6) VALUE "A B C ".
       PROCEDURE DIVISION.
           INSPECT X REPLACING ALL SPACE BY "QR".
           DISPLAY X.
           STOP RUN.
