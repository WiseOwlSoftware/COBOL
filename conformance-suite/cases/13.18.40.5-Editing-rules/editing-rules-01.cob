      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1_picture_special_insertion
      *> rules: [GR-13.18.40.5-4]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> ISO §2023:13.18.40.5 editing rule 4 PICTURE clause (special
      *> insertion editing) —
      *> "The symbol '.' is used as the special insertion editing
      *> symbol. Special insertion editing results in the period
      *> character occupying the same character position in the edited
      *> item as the symbol '.' occupies in character-string-1."
      *>   python scripts/spec/cite.py --check 13.18.40.5 "Special
      *>   insertion editing results in the period character occupying
      *>   the same character position in the edited item as the symbol
      *>   '.' occupies in character-string-1."
      *>   -> OK  §2023:13.18.40.5 GR4  (Editing rules)
      *>
      *> ⛔ THE RULE IS ABOUT A POSITION, so a fixture that only showed
      *> "a period appears somewhere" would not exercise it. Three
      *> masks are used whose '.' sits at THREE DIFFERENT character
      *> positions, and for each the actual character at that position
      *> and at its two neighbours is displayed. The edited items are
      *> moved to alphanumeric items first (Table 16 of §2023:14.9.25 gives
      *> Yes for numeric-edited into alphanumeric) so the window is cut
      *> with plain reference modification.
      *>
      *>   EA  PIC 9(4).99   7 positions; '.' is the 5th symbol of
      *>                     character-string-1, so the period shall be
      *>                     at position 5 and TA(4:3) shall read 3.5
      *>   EB  PIC 9.9(4)    6 positions; '.' is the 2nd symbol, so
      *>                     TB(1:3) shall read 3.5
      *>   EZ  PIC ***.**    6 positions; '.' is the 4th symbol, so
      *>                     TC(3:3) shall read *.*
      *>
      *> NAMING. The third item is EZ, not the EC the mask order would
      *> suggest: §2023:8.9 lists EC among the reserved words and §2023:8.3.2.4.1
      *> says "Reserved words shall not be used as system-names or
      *> user-defined words.", so EC is not available here.
      *>
      *> THE VALUES. §2023:14.6.8.2 GR5 sends a fixed-point numeric
      *> sending operand to §2023:13.18.40's editing rules for a
      *> numeric-edited receiving item, and the special insertion
      *> symbol is also the decimal point about which that alignment
      *> happens:
      *>   MOVE 3.5 TO EA — four integer digit positions and two
      *>     fractional ones, so 0003 . 50: [0003.50].
      *>   MOVE 3.5 TO EB — one integer digit position and four
      *>     fractional ones, so 3 . 5000: [3.5000].
      *>   MOVE 0 TO EZ — every numeric character position is the
      *>     zero-suppression symbol '*' and the value is zero, so
      *>     editing rule 7b applies: "all character positions of the
      *>     item will contain the character asterisk, but the decimal
      *>     separator, when specified, will appear in the item" —
      *>     [***.**]. This leg is the sharpest reading of rule 4: the
      *>     period holds its position even when every digit position
      *>     around it has been replaced.
      *>
      *> DISTINGUISHABILITY. An implementation that appended the period
      *> at a fixed place (say always before the last two positions),
      *> or that dropped it under full asterisk replacement, or that
      *> aligned the value without regard to where the symbol stands,
      *> would move at least one of the three windows off 3.5 / 3.5 /
      *> *.* while the bracketed images stayed plausible.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1PSINS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EA PIC 9(4).99.
       01 EB PIC 9.9(4).
       01 EZ PIC ***.**.
       01 TA PIC X(7).
       01 TB PIC X(6).
       01 TC PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 3.5 TO EA.
           MOVE 3.5 TO EB.
           MOVE 0 TO EZ.
           MOVE EA TO TA.
           MOVE EB TO TB.
           MOVE EZ TO TC.
           DISPLAY "EA=[" EA "]".
           DISPLAY "EB=[" EB "]".
           DISPLAY "EZ=[" EZ "]".
           DISPLAY "A456=[" TA(4:3) "]".
           DISPLAY "B123=[" TB(1:3) "]".
           DISPLAY "C345=[" TC(3:3) "]".
           EXIT PROGRAM.
       END PROGRAM L1PSINS.
      *>--- test
      *> id: pb3664_edited_sign_stored_value
      *> rules: [GR-13.18.40.5-5, GR-13.18.40.5-6, GR-14.9.25.4-6]
      *> accept: [85, 2002, 2014, 2023]
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3664.
      * kb/Work PB3664 - the editing sign follows the value the
      * receiver ENDS UP HOLDING, never the sending value.
      * 13.18.40.5 rule 5: "Table 8, Results of fixed insertion
      * editing, shows the character(s) produced by an editing sign
      * control symbol, depending on the value of the data item" -
      * Table 8's first column is "Positive or zero value". 14.9.25.4
      * rule 6 sends a numeric-edited receiver to 14.6.8.2 rule 5,
      * "further alignment, zero fill or truncation, and transfer of
      * digits take place as described in the general rules and
      * editing rules in 13.18.40", so a sending -0.001 moved into an
      * item with two fraction digits stores ZERO (8.8.4.2.4 says the
      * same of comparisons: "Zero is considered a unique value
      * regardless of the sign").
      *
      *   S  PIC S9V999 VALUE -0.001, moved to each edited item:
      *        -9.99  -> " 0.00"    +9.99 -> "+0.00"
      *        9.99CR -> "0.00  "   9.99DB -> "0.00  "
      *        --9.99 -> "  0.00"   ++9.99 -> " +0.00"
      *   T  PIC S9(3) VALUE -100 into two integer digits holds 00:
      *        -99 -> " 00"   99- -> "00 "   99CR -> "00  "
      *   U  PIC S9V999 VALUE -0.012 keeps its sign (value -0.01):
      *        -9.99 -> "-0.01"   9.99CR -> "0.01CR"
      *   V  the same value through a signed numeric (S9V99) gives
      *        the same image as the direct move.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S            PIC S9V999 VALUE -0.001.
       01  T            PIC S9(3)  VALUE -100.
       01  U            PIC S9V999 VALUE -0.012.
       01  N            PIC S9V99.
       01  E1           PIC -9.99.
       01  E2           PIC +9.99.
       01  E3           PIC 9.99CR.
       01  E4           PIC 9.99DB.
       01  E5           PIC --9.99.
       01  E6           PIC ++9.99.
       01  E7           PIC -99.
       01  E8           PIC 99-.
       01  E9           PIC 99CR.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE S TO E1 E2 E3 E4 E5 E6
           DISPLAY "S [" E1 "][" E2 "][" E3 "][" E4 "][" E5 "][" E6 "]"
           MOVE T TO E7 E8 E9
           DISPLAY "T [" E7 "][" E8 "][" E9 "]"
           MOVE U TO E1 E3
           DISPLAY "U [" E1 "][" E3 "]"
           MOVE S TO N
           MOVE N TO E1
           DISPLAY "V [" E1 "]"
           MOVE S TO E1
           DISPLAY "V [" E1 "]"
           EXIT PROGRAM.
       END PROGRAM PB3664.
      *>--- test
      *> id: pb4799_implied_point_ends_suppression
      *> rules: [GR-13.18.40.5-6, GR-13.18.40.5-7]
      *> accept: [85, 2002, 2014, 2023]
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4799.
      * kb/Work PB4799 - the IMPLIED decimal point V ends zero and
      * floating suppression exactly as the special insertion '.' does.
      * 13.18.40.5 rule 7 a) "the corresponding replacement character is
      * placed into any character position immediately preceding
      * whichever of the following is encountered first" - the first
      * nonzero numeric character, the first position with no zero
      * suppression, or "the decimal point position"; rule 7 b) "If the
      * value is not zero, the result is the same as if the zero
      * suppression were defined only to the left of the decimal point
      * position"; rule 6 says the same of floating insertion. V holds
      * no character position, so the positions right of it are NOT
      * suppression positions: they show their digits, zeros included.
      *   python scripts/spec/cite.py --check 13.18.40.5 "the result is
      *   the same as if the floating insertion editing were defined
      *   only to the left of the decimal point position"  -> OK
      * Values (item V1 PIC 99V99 holding 0.05, V2 holding 7.05, V0
      * holding 0), every line derived by hand from the rules:
      *   ZZVZZ  0.05 -> digits 0005; Z,Z suppress the integer zeros,
      *                  the walk stops at the point; fraction 05 shows:
      *                  [  05]. The defect printed [   5].
      *   **V**  0.05 -> [**05]   (asterisk replacement, same walk)
      *   $$V$$  0.05 -> [ $05]  (first $ is the limit, integer digit 0
      *                  suppressed, $ lands in the position before the
      *                  point, fraction 05 shows)
      *   --V--  0.05 -> [  05]  (positive: the sign position is space)
      *   ZZVZZ  7.05 -> [ 705]
      *   ZZVZZ  0    -> [    ] (rule 7 b: zero, Z: all spaces)
      *   **V**  0    -> [****] (rule 7 b: zero, all asterisks)
      * Each leg can fail: a walk that runs past V blanks the fraction
      * zero ([   5], [ 705] -> [ 7 5]).
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V1 PIC 99V99 VALUE 0.05.
       01 V2 PIC 99V99 VALUE 7.05.
       01 V0 PIC 99V99 VALUE 0.
       01 EA PIC ZZVZZ.
       01 EB PIC **V**.
       01 EC2 PIC $$V$$.
       01 ED PIC --V--.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE V1 TO EA DISPLAY "A=[" EA "]"
           MOVE V1 TO EB DISPLAY "B=[" EB "]"
           MOVE V1 TO EC2 DISPLAY "C=[" EC2 "]"
           MOVE V1 TO ED DISPLAY "D=[" ED "]"
           MOVE V2 TO EA DISPLAY "E=[" EA "]"
           MOVE V0 TO EA DISPLAY "F=[" EA "]"
           MOVE V0 TO EB DISPLAY "G=[" EB "]"
           EXIT PROGRAM.
       END PROGRAM PB4799.
      *>--- test
      *> id: pb4515_zero_suppress_stored_value_zero
      *> rules: [GR-13.18.40.5-6, GR-13.18.40.5-7, GR-14.6.8.2-5]
      *> accept: [85]
      *>---
      *> kb/Work PB4515 - an all-zero-suppression picture tests "the value of the data to be stored", and
      *> that is the value the item ENDS UP HOLDING after the store's truncation, not the sending value.
      *> ISO/IEC 1989:2023 13.18.40.5 rule 7 b): "If the value is zero and the zero-suppression symbol is
      *> the symbol 'Z', all character positions of the item will contain the character space. If the value
      *> is zero and the zero-suppression symbol is the symbol '*', all character positions of the item will
      *> contain the character asterisk, but the decimal separator, when specified, will appear in the
      *> item." Rule 6 b) says the same of an all-floating-insertion picture: "If the value is zero, all
      *> character positions will contain the space character."
      *> WHICH value is stored is settled by 14.6.8.2 rule 5: a numeric-edited receiver takes "further
      *> alignment, zero fill or truncation" as 13.18.40 describes, so the HIGH-order digits a picture
      *> cannot show are truncated away: 1000 into a picture of three integer digit positions stores 000.
      *> Until kb/Work PB4515 the zero test read the pre-truncation sending value, so the BLANK WHEN ZERO
      *> guard (kb/Work PB566, which reads the stored digits) blanked while the same stores into the plain
      *> pictures printed a decimal point and zeros of a value that is zero.
      *>
      *> Each expected line is derived from the rules above, not from the compiler:
      *>   STAR-TRUNC   1000 -> PIC ***.**: three integer positions keep 000, two fraction positions 00; zero,
      *>                '*' -> six positions asterisks, the decimal point kept: "***.**".
      *>   ZED-TRUNC    1000 -> PIC ZZZ.ZZ: zero, 'Z' -> all six positions spaces (the point is a position too).
      *>   BWZ-TRUNC    1000 -> PIC ZZ9.99 BLANK WHEN ZERO: the stored 000.00 is zero -> six spaces.
      *>   PLUS-TRUNC   1000 -> PIC ++++.++: three integer digit positions (the first '+' is the symbol itself,
      *>                rule 6 fourth paragraph) keep 000; zero, floating insertion, rule 6 b) -> seven spaces.
      *>   MINUS-TRUNC  1000 -> PIC ----.--: the same with the minus -> seven spaces.
      *>   STAR-ZERO    0 -> PIC ***.**: "***.**" (the sending zero, the case that always worked).
      *>   STAR-NZ      1000.5 -> PIC ***.**: 000.50 is NOT zero -> rule 7 b) first sentence, the result is the
      *>                same as zero suppression to the left of the point only: "***.50".
      *>   ZED-NZ       1000.5 -> PIC ZZZ.ZZ: 000.50 -> "   .50".
      *>   STAR-KEEP    1234 -> PIC ***.**: the stored digits are 234.00 -> "234.00" (high-order 1 truncates).
      *>   STAR-LOW     5 -> PIC ***.**: "**5.00".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4515STORZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-STAR   PIC ***.**.
       01 WS-ZED    PIC ZZZ.ZZ.
       01 WS-BWZ    PIC ZZ9.99 BLANK WHEN ZERO.
       01 WS-PLUS   PIC ++++.++.
       01 WS-MINUS  PIC ----.--.
       PROCEDURE DIVISION.
       PB4515-LEAD.
           MOVE 1000 TO WS-STAR WS-ZED WS-BWZ WS-PLUS WS-MINUS
           DISPLAY "STAR-TRUNC[" WS-STAR "]"
           DISPLAY "ZED-TRUNC[" WS-ZED "]"
           DISPLAY "BWZ-TRUNC[" WS-BWZ "]"
           DISPLAY "PLUS-TRUNC[" WS-PLUS "]"
           DISPLAY "MINUS-TRUNC[" WS-MINUS "]"
           MOVE 0 TO WS-STAR
           DISPLAY "STAR-ZERO[" WS-STAR "]"
           MOVE 1000.5 TO WS-STAR WS-ZED
           DISPLAY "STAR-NZ[" WS-STAR "]"
           DISPLAY "ZED-NZ[" WS-ZED "]"
           MOVE 1234 TO WS-STAR
           DISPLAY "STAR-KEEP[" WS-STAR "]"
           MOVE 5 TO WS-STAR
           DISPLAY "STAR-LOW[" WS-STAR "]"
           EXIT PROGRAM.
       END PROGRAM PB4515STORZ.
      *>--- test
      *> id: pb4514_deedit_floating_plus_sign
      *> rules: [GR-13.18.40.5-6, GR-14.9.25.4-6]
      *> accept: [85]
      *>---
      *> kb/Work PB4514 - de-editing a numeric-edited item recovers the sign of a FLOATING '+' string as
      *> well as of a floating '-' one.
      *> ISO/IEC 1989:2023 14.9.25.4 general rule 6 d) 1: "If the category of the sending operand is
      *> numeric-edited, the content of the sending operand shall be as specified in 14.6.13.2, Incompatible
      *> data, and de-editing establishes the operand's numeric value, which may be signed." The value an
      *> image holds is the one editing produced it from, so the sign is the one 13.18.40.5 rule 5 / rule 6
      *> / Table 9 put there: the floating '+' symbol is '+' for a positive or zero value and '-' for a
      *> negative one, the floating '-' symbol is a space for a positive or zero value and '-' for a negative
      *> one, and either lands at the rightmost suppressed position of its string (rule 6 a).
      *> Until kb/Work PB4514 the de-edit read the sign of a floating string only when the mask had a
      *> floating '-', so a negative PIC ++++9.99 image moved to a numeric item came out positive.
      *>
      *> The receiver is a SIGN LEADING SEPARATE numeric item, read back through a numeric-edited PIC
      *> +9(5).99 so the printed sign is the stored sign and nothing else. Each expected line is derived
      *> from the rules above, not from the compiler:
      *>   A  -1234.5 -> PIC ++++9.99: four integer digit positions, the leading '+' is the symbol itself and
      *>      lands at the leftmost position since 1234 fills the digit positions: "-1234.50"; de-edited
      *>      -1234.50 stored in S9(5)V99, printed "-01234.50".
      *>   B  1234.5 -> "+1234.50", printed "+01234.50" (the positive control that always worked).
      *>   C  -5.25 -> "   -5.25": the sign lands at the rightmost suppressed position, immediately left
      *>      of the fixed '9'; de-edited -5.25 -> "-00005.25".
      *>   D  -0.5 -> "   -0.50"; -> "-00000.50".
      *>   E  0 -> "   +0.00" (zero takes the positive-or-zero column of Table 9); de-edited zero is
      *>      unsigned -> "+00000.00".
      *>   F  -1234.5 -> PIC ----9.99: "-1234.50" -> "-01234.50" (the floating '-' control).
      *>   G  1234.5 -> PIC ----9.99: " 1234.50" -> "+01234.50".
      *>   H  -5.25 -> PIC ----9.99: "   -5.25" -> "-00005.25".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4514DEEDF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-EP    PIC ++++9.99.
       01 WS-EM    PIC ----9.99.
       01 WS-N     PIC S9(5)V99 SIGN LEADING SEPARATE.
       01 WS-OUT   PIC +9(5).99.
       PROCEDURE DIVISION.
       PB4514-LEAD.
           MOVE -1234.5 TO WS-EP
           MOVE WS-EP TO WS-N
           MOVE WS-N TO WS-OUT
           DISPLAY "A[" WS-EP "] [" WS-OUT "]"
           MOVE 1234.5 TO WS-EP
           MOVE WS-EP TO WS-N
           MOVE WS-N TO WS-OUT
           DISPLAY "B[" WS-EP "] [" WS-OUT "]"
           MOVE -5.25 TO WS-EP
           MOVE WS-EP TO WS-N
           MOVE WS-N TO WS-OUT
           DISPLAY "C[" WS-EP "] [" WS-OUT "]"
           MOVE -0.5 TO WS-EP
           MOVE WS-EP TO WS-N
           MOVE WS-N TO WS-OUT
           DISPLAY "D[" WS-EP "] [" WS-OUT "]"
           MOVE 0 TO WS-EP
           MOVE WS-EP TO WS-N
           MOVE WS-N TO WS-OUT
           DISPLAY "E[" WS-EP "] [" WS-OUT "]"
           MOVE -1234.5 TO WS-EM
           MOVE WS-EM TO WS-N
           MOVE WS-N TO WS-OUT
           DISPLAY "F[" WS-EM "] [" WS-OUT "]"
           MOVE 1234.5 TO WS-EM
           MOVE WS-EM TO WS-N
           MOVE WS-N TO WS-OUT
           DISPLAY "G[" WS-EM "] [" WS-OUT "]"
           MOVE -5.25 TO WS-EM
           MOVE WS-EM TO WS-N
           MOVE WS-N TO WS-OUT
           DISPLAY "H[" WS-EM "] [" WS-OUT "]"
           EXIT PROGRAM.
       END PROGRAM PB4514DEEDF.
