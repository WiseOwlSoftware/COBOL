*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb3562_group_move_function_below_2002
*> rules: [GR-14.9.25.4-4, RV-15.13.4-1]
*>---
*> kb/Work PB3562, the negative of pb3562_group_move_function_values:
*> BOOLEAN-OF-INTEGER (ISO 15.13) and usage bit are COBOL-2002
*> introductions, so a MOVE of the function value to a group is refused
*> at COBOL-85 by name (COBOL1502, the intrinsic window gate) and
*> accepted from 2002 on.
identification division.
program-id. pb3562n1.
data division.
working-storage section.
01 g.
   05 gx pic x(8).
procedure division.
main-para.
    move function boolean-of-integer(165 8) to g
    stop run.
end program pb3562n1.
*>--- test
*> id: pb3562_group_move_function_values
*> rules: [GR-14.9.25.4-4, RV-15.13.4-1, GR-15.2-2]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
*> kb/Work PB3562. A MOVE to an ALPHANUMERIC GROUP is ISO 14.9.25.4
*> GR4's group move:
*>   cite.py --check 14.9.25.4 "there is no conversion of data from one form of internal representation to another"
*>   -> OK  14.9.25.4 4)  (General rules)
*> so a sender's REPRESENTATION lands in the group's storage, whatever its
*> usage. A boolean function's returned value has one:
*>   cite.py --check 15.13.4 "The returned value is a boolean item of usage bit"
*>   -> OK  15.13.4 1)  (Returned value rule)
*>   cite.py --check 15.2 "Boolean functions have an implicit usage bit"
*>   -> OK  15.2 2)  (Types of functions)
*> and a USAGE clause at a group level "applies only to each elementary
*> item in the group":
*>   cite.py --check 13.18.60.4 "If the USAGE clause is specified or implied at a group level, it applies only to each elementary item in the group"
*>   -> OK  13.18.60.4 1)  (General rules)
*> so G8 and G16 below are ALPHANUMERIC groups of eight and sixteen
*> one-bit items (one and two bytes of packed bits, 8.5.1.6.3), and the
*> function value lands as its packed bits, exactly as an elementary
*> USAGE BIT item holding the same value does (control I1).
*> A national function's value is usage national (15.2 3), so it lands as
*> two UTF-16BE bytes a position, as a national item does (control N2).
*> Usage bit, usage national and the boolean functions are new in 2002.
*> EXPECTED OUTPUT, derived line by line:
*>   F1  BOOLEAN-OF-INTEGER(165 8): 165 = 128+32+4+1, 15.13.4 1) "the
*>       rightmost boolean position is the low-order binary digit" ->
*>       10100101. (Before the fix the group held the TEXT of the value,
*>       its first character '1' = X"31" = 00110001.)
*>   F2  BOOLEAN-OF-INTEGER(43690 16): 43690 = X"AAAA" -> 1010101010101010
*>       (before: the text's first two characters, 0011000100110000).
*>   F3  BOOLEAN-OF-INTEGER(165 8) into H8, a GROUP-USAGE BIT group (an
*>       elementary bit item for MOVE, 14.9.25.4 GR4): 10100101.
*>   N1  NATIONAL-OF("GH") into NG, an alphanumeric group holding a
*>       PIC N(2) item: the two national characters GH.
*>   N2  the national item NI (N"AB") into NG: AB (control).
*>   N3  the national literal N"EF" into NG: its value is "the string of
*>       national characters" (8.3.3.5.4 GR3 b), usage national, so EF.
*>       (Before the fix the literal's two characters landed as two
*>       alphanumeric bytes, X"4546", read back as the one character
*>       U+4546.)
*>   I1  the bit item E8 (10100101) into G8: 10100101 (control).
identification division.
program-id. pb3562fv.
data division.
working-storage section.
01 g8 usage bit.
   05 gb occurs 8 times pic 1.
01 g16 usage bit.
   05 gc occurs 16 times pic 1.
01 h8 group-usage bit.
   05 hb occurs 8 times pic 1.
01 e8 pic 1(8) usage bit value b"10100101".
01 ng.
   05 nn pic n(2).
01 ni pic n(2) value n"AB".
procedure division.
main-para.
    move function boolean-of-integer(165 8) to g8
    if gb(1) = b"1" and gb(2) = b"0" and gb(3) = b"1" and gb(4) =
       b"0" and gb(5) = b"0" and gb(6) = b"1" and gb(7) = b"0" and
       gb(8) = b"1"
       display "F1 T" else display "F1 F" end-if
    move function boolean-of-integer(43690 16) to g16
    if gc(1) = b"1" and gc(2) = b"0" and gc(3) = b"1" and gc(4) =
       b"0" and gc(5) = b"1" and gc(6) = b"0" and gc(7) = b"1" and
       gc(8) = b"0" and gc(9) = b"1" and gc(10) = b"0" and gc(11) =
       b"1" and gc(12) = b"0" and gc(13) = b"1" and gc(14) = b"0"
       and gc(15) = b"1" and gc(16) = b"0"
       display "F2 T" else display "F2 F" end-if
    move function boolean-of-integer(165 8) to h8
    if hb(1) = b"1" and hb(2) = b"0" and hb(3) = b"1" and hb(4) =
       b"0" and hb(5) = b"0" and hb(6) = b"1" and hb(7) = b"0" and
       hb(8) = b"1"
       display "F3 T" else display "F3 F" end-if
    move function national-of("GH") to ng
    if nn = n"GH" display "N1 T" else display "N1 F" end-if
    move ni to ng
    if nn = n"AB" display "N2 T" else display "N2 F" end-if
    move n"EF" to ng
    if nn = n"EF" display "N3 T" else display "N3 F" end-if
    move e8 to g8
    if gb(1) = b"1" and gb(2) = b"0" and gb(3) = b"1" and gb(4) =
       b"0" and gb(5) = b"0" and gb(6) = b"1" and gb(7) = b"0" and
       gb(8) = b"1"
       display "I1 T" else display "I1 F" end-if
    GOBACK.
end program pb3562fv.
*>--- test
*> id: ec_data_overflow
*> rules: [GR-14.9.25.4-6]
*> accept: [2023]
*> portable: unverified
*>---
      *> EC-DATA-OVERFLOW (ISO §2023:14.9.25.4 GR6d.4.a; Table 13 Fatal): "If the algebraic value of the sending
      *> operand is farther from zero than is permitted by the usage specifications of the receiving data item,
      *> the EC-DATA-OVERFLOW exception condition is set to exist, and the content of the receiving data item is
      *> undefined."  MOVE-only (an arithmetic ±Inf result is the valid §2023:14.6.8.3 GR1 value, never this EC), and
      *> an underflow to zero is not this EC.  Observed via a USE declarative + RESUME AT NEXT STATEMENT.
      *>
      *> The rule binds a receiver "described with a standard floating-point usage" — FLOAT-BINARY-32/-64 here
      *> (§2023:13.18.60.4 GR14/GR15).  For COMP-1/COMP-2/FLOAT-SHORT/-LONG/-EXTENDED §2023:14.6.8.3 GR1 leaves the
      *> conversion exceptions to the implementor, and WiseOwl COBOL's determination is the SAME condition — one
      *> rule for every float receiver (CONFORMANCE.md §7).
      *>
      *> ⛔ R4-R7 EXIST BECAUSE THE DOUBLE ARM WAS NOT CHECKED AT ALL (kb/Work PB271).  This header used to say
      *> "a double receiver cannot overflow from a finite double" — true, and beside the point: a STANDARD-DECIMAL
      *> sending value reaches ±9.999E+6144 and collapses to ±Infinity in the conversion, so the double arm's bare
      *> cast and the single arm's finite-source guard both saw an already-infinite source and raised nothing.
      *> MOVE 1.0E+400 TO a FLOAT-BINARY-64 stored +Infinity silently, at every checking level.
      >>TURN EC-DATA-OVERFLOW CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EC-DOVF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-S   USAGE COMP-1.
       01 WS-BIG USAGE COMP-2 VALUE 1.0E300.
       01 WS-D2  USAGE COMP-2.
       01 WS-B64 USAGE FLOAT-BINARY-64.
       01 WS-B32 USAGE FLOAT-BINARY-32.
       01 WS-FL  USAGE FLOAT-LONG.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-OVERFLOW.
       H-P.
           DISPLAY "CAUGHT=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "R1-OVERFLOW".
           MOVE WS-BIG TO WS-S.
           DISPLAY "R2-DOUBLE-NOOVF".
           MOVE WS-BIG TO WS-D2.
           DISPLAY "R3-UNDERFLOW".
           MOVE 1.0E-50 TO WS-S.
      *> A literal past binary64 into each standard floating-point usage, then into the implementor-defined
      *> FLOAT-LONG.  The sending value is a decimal128 intermediate; the receiver's usage cannot hold it.
           DISPLAY "R4-B64-OVERFLOW".
           MOVE 1.0E+400 TO WS-B64.
           DISPLAY "R5-B32-OVERFLOW".
           MOVE 1.0E+400 TO WS-B32.
           DISPLAY "R6-FLOATLONG-OVERFLOW".
           MOVE 1.0E+400 TO WS-FL.
      *> ...and the other direction is NOT this EC: a value below the receiver's smallest magnitude converts
      *> to zero, which no rule makes an overflow.
           DISPLAY "R7-B64-UNDERFLOW".
           MOVE 1.0E-400 TO WS-B64.
           DISPLAY "DONE".
           GOBACK.
END PROGRAM EC-DOVF.
*>--- test
*> id: pb2639_binary_minvalue_unsigned_magnitude
*> rules: [GR-14.9.25.4-6]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB2639 - the absolute value of the LARGEST-MAGNITUDE
      *>   signed 16-byte binary value, -2**127, is representable: an
      *>   unsigned 16-byte COMP-5 receiver holds 2**127 (its container
      *>   is [0, 2**128), 13.18.60.4 GR12).
      *>   14.9.25.4 GR6 b: "When an unsigned numeric item is the
      *>   receiving item, the absolute value of the sending value is
      *>   used". 14.7.5 rule 3: a size error only when the result is
      *>   "further from zero than permitted for the associated
      *>   resultant data item" - 2**127 is not.
      *>   S holds the 16-byte signed minimum 8000...00 (the container's
      *>   own bit pattern, written through the alphanumeric overlay).
      *>   Expected: no size error, U holds 2**127, whose container
      *>   image is 8000...00 again; the no-phrase statement stores it too.
      *>   cite.py --check 14.9.25.4 "When an unsigned numeric item is
      *>   the receiving item, the absolute value of the sending value
      *>   is used" -> OK 14.9.25.4 6)
      *>   cite.py --check 14.7.5 "further from zero than permitted for
      *>   the associated resultant data item" -> OK 14.7.5 3)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2639MV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 S PIC S9(19) COMP-5.
       01 GX REDEFINES G PIC X(16).
       01 H.
          05 U PIC 9(19) COMP-5 VALUE 7.
       01 HX REDEFINES H PIC X(16).
       PROCEDURE DIVISION.
       MAIN.
           MOVE X"80000000000000000000000000000000" TO GX.
           COMPUTE U = S
               ON SIZE ERROR DISPLAY "size error"
               NOT ON SIZE ERROR DISPLAY "stored"
           END-COMPUTE.
           IF HX = X"80000000000000000000000000000000"
               DISPLAY "U holds 2**127"
           ELSE
               DISPLAY "U was not stored".
           MOVE X"00000000000000000000000000000007" TO HX.
           COMPUTE U = S.
           IF HX = X"80000000000000000000000000000000"
               DISPLAY "no-phrase U holds 2**127"
           ELSE
               DISPLAY "no-phrase U was not stored".
           GOBACK.
END PROGRAM PB2639MV.
*>--- test
*> id: pb426_alnum_sender_31_digit_receiver
*> rules: [GR-14.9.25.4-6]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:14.9.25.4 GR6d 3 — THE SIZE RULE SEEN WHOLE, at the earliest edition with a receiver wide
      *> enough to hold the entire windowed operand (a 19-31 digit fixed-point item is COBOL-2002,
      *> §2023:8.3.3.3.2; at COBOL-85 the eighteen-digit ceiling truncates the window before it can be read
      *> back, which is why 85/pb426_alnum_sender_31_character_cap measures the rule a different way).
      *> Checking is DELIBERATELY not enabled here — leg 2's sender is not all digits, and the condition
      *> that would raise for it is the subject of the sibling golden
      *> 2002/pb426_alnum_sender_data_incompatible.
      *>
      *> THE RULES, --check validated:
      *>   cite.py --check 14.9.25.4 "When the sending operand is described as alphanumeric or national,
      *>     the sending operand is treated as if it were an unsigned integer of category numeric"
      *>     -> OK §2023:14.9.25.4 GR6 3.
      *>   cite.py --check 14.9.25.4 "in which case the rightmost 31 character positions are used"
      *>     -> OK §2023:14.9.25.4 GR6 3.  (sub-rule a — the DATA ITEM size rule)
      *>   cite.py --check 14.9.25.4 "only the rightmost 31 characters in the literal are used"
      *>     -> OK §2023:14.9.25.4 GR6 3.  (sub-rule c — the LITERAL size rule, leg 3)
      *>
      *> WHY EACH LEG CAN FAIL:
      *>   1  A40 -> PIC 9(31).  The receiver holds the whole windowed operand, so the window is visible in
      *>      full: A40's rightmost 31 character positions are "0123456789012345678901234567890".  Before
      *>      kb/Work PB426 the decode read all forty positions into a signed Int128, WRAPPED, and stored
      *>      7560297064841152750825838277934 — the low-order 31 digits of the two's-complement value.
      *>   2  EMB -> PIC 9(31).  THE DISCRIMINATOR BETWEEN THE TWO READINGS OF THE CAP.  EMB holds 34
      *>      character positions of which 29 are digits.  The rule caps CHARACTER POSITIONS, so the
      *>      operand is EMB's rightmost 31 positions, "456789012345678901234567890ABCD", whose digits are
      *>      the 27-digit 456789012345678901234567890 -> 0000456789012345678901234567890.  Capping at 31
      *>      DIGIT characters instead would never fire (there are only 29) and would answer
      *>      0012456789012345678901234567890.  §2023:14.6.13.2 is what makes the two differ: a non-digit
      *>      position contributes no digit but still OCCUPIES a position.
      *>   3  A 40-character alphanumeric LITERAL -> PIC 9(31).  Sub-rule c is a separate sentence of the
      *>      standard from sub-rule a and a separate emit site in the compiler (the literal operand, not a
      *>      field read); it must window identically -> 0123456789012345678901234567890.
      *>   4  A31 -> PIC 9(31).  Exactly AT the cap, so unwindowed: the control that fails an off-by-one
      *>      window (a rightmost-30 window would drop its leading 1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB426W2002.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A40 PIC X(40) VALUE "1234567890123456789012345678901234567890".
       01 A31 PIC X(31) VALUE "1234567890123456789012345678901".
       01 EMB PIC X(34) VALUE "12X456789012345678901234567890ABCD".
       01 R31 PIC 9(31).
       PROCEDURE DIVISION.
       MAIN.
           MOVE A40 TO R31
           DISPLAY "1-A40-TO-31=" R31
           MOVE EMB TO R31
           DISPLAY "2-EMB-TO-31=" R31
           MOVE "1234567890123456789012345678901234567890" TO R31
           DISPLAY "3-LIT-TO-31=" R31
           MOVE A31 TO R31
           DISPLAY "4-A31-TO-31=" R31
           GOBACK.
END PROGRAM PB426W2002.
*>--- test
*> id: pb426_alnum_sender_data_incompatible
*> rules: [GR-14.9.25.4-6]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:14.9.25.4 GR6d 1 — THE POSITIVE CONTROL FOR THE ALPHANUMERIC SENDER'S EXCEPTION CONDITION,
      *> at the earliest edition that has the checking model it needs (>>TURN is COBOL-2002, §2023:7.3.25 —
      *> negative/pb844-ec-data-incompatible-turn-below-2002 pins its refusal below that).
      *>
      *> THE RULES, --check validated:
      *>   cite.py --check 14.9.25.4 "Otherwise, if the content of the sending operand would result in a
      *>     false value in a numeric class condition, the EC-DATA-INCOMPATIBLE exception condition is set
      *>     to exist" -> OK §2023:14.9.25.4 GR6 1.
      *>   cite.py --check 8.8.4.4.4 "If the category of the data item referenced by identifier-1 is not
      *>     numeric, the condition is true if the content of the data item referenced by identifier-1
      *>     consists entirely of the characters" -> OK §2023:8.8.4.4.4 GR3n 2 — the class condition 14.9.25.4 GR6 d) 1
      *>     defers to, and therefore the exact reason every sender in this program is all digits.
      *>
      *> WHY EACH LEG CAN FAIL.  EC-DATA-INCOMPATIBLE CHECKING is ON for the whole program and every
      *> sending operand below consists entirely of the characters 0-9, so §2023:8.8.4.4.4 GR3n 2 makes each
      *> content TRUE in a numeric class condition and GR6 d) 1 sets NO condition: the run completes and
      *> FUNCTION EXCEPTION-STATUS stays spaces.
      *>   1  MOVE "12" TO PIC 9(3) -> 012.  The shape kb/Work PB844 names as the positive beside its
      *>      negative: the move is valid (§2023:14.9.25.3 Table 16) and nothing is raised.
      *>   2  A40 -> PIC 9(9) -> 234567890.  FORTY character positions, every one a digit: the class
      *>      condition is over the WHOLE content, so an implementation that tested only the rightmost 31
      *>      would pass this leg — and one that raised merely because the operand is over-long, or because
      *>      it is alphanumeric at all, fails it.  The value is still §2023:14.9.25.4 GR6d 3's windowed one.
      *>   3  The same into PIC ZZZ9 -> 7890, the numeric-EDITED receiving arm of GR6 d) under checking.
      *>   4  FUNCTION EXCEPTION-STATUS is spaces — the standing evidence that no condition was set to
      *>      exist by any leg above.  Without it a silent raise-and-ignore would read as a pass.
      *> The RAISING half of GR6 d) 1 is MoveAlphanumericSenderTests: EC-DATA-INCOMPATIBLE is fatal
      *> (§2023:14.6.13.1.6 Table 13), so the run unit terminates abnormally and no .out can record it.
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB426E2002.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A40 PIC X(40) VALUE "1234567890123456789012345678901234567890".
       01 N3  PIC 9(3).
       01 R9  PIC 9(9).
       01 NE  PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "12" TO N3
           DISPLAY "1-LIT-TO-3=" N3
           MOVE A40 TO R9
           DISPLAY "2-A40-TO-9=" R9
           MOVE A40 TO NE
           DISPLAY "3-A40-TO-EDITED=" NE
           IF FUNCTION EXCEPTION-STATUS = SPACE
               DISPLAY "4-STATUS=NONE"
           ELSE
               DISPLAY "4-STATUS=" FUNCTION EXCEPTION-STATUS
           END-IF
           GOBACK.
END PROGRAM PB426E2002.
*>--- test
*> id: pb844-ec-data-incompatible-turn-below-2002
*> rules: [GR-14.9.25.4-6]
*> portable: unverified
*>---
      *> ISO §2023:7.3.25 — the >>TURN compiler directive, and with it the whole EC checking model, is a
      *> COBOL-2002 introduction: at --std 85 the version-conformance pass rejects it (COBOL0900).
      *>
      *> THIS IS THE EDITION FLOOR OF §2023:14.9.25.4 GR6d 1, not a bare directive test. The rule —
      *>   cite.py --check 14.9.25.4 "Otherwise, if the content of the sending operand would result in a
      *>     false value in a numeric class condition, the EC-DATA-INCOMPATIBLE exception condition is set
      *>     to exist" -> OK §2023:14.9.25.4 GR6 1.
      *> — is stated at every edition, but its only OBSERVABLE consequence is the exception condition, and
      *> a program can request that the condition be checked only from COBOL-2002 onward. So the MOVE below
      *> is legal COBOL-85 (§2023:14.9.25.3 Table 16 admits alphanumeric -> numeric) and stays legal here; what
      *> COBOL-85 refuses is the REQUEST TO CHECK it. The positive halves are
      *> 2002/pb426_alnum_sender_data_incompatible (checking on, no false raise) and
      *> MoveAlphanumericSenderTests (checking on, the raise).
      *>
      *> The fixture's only 2002+ construct is the directive: delete the first line and it compiles at 85,
      *> which is what makes COBOL0900 here attributable to the directive and to nothing else.
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB844N85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AQ PIC X VALUE "Q".
       01 N3 PIC 9(3).
       PROCEDURE DIVISION.
       MAIN.
           MOVE AQ TO N3
           DISPLAY N3
           STOP RUN.
*>--- test
*> id: l1_move_numeric_sign_rules
*> rules: [GR-14.9.25.4-6, GR-14.9.25.4-9]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:14.9.25.4 GR6d.2.a and b. MOVE statement — the SIGN rules for a numeric sending
      *> operand ("When the sending operand is numeric, or is the numeric value produced by
      *> de-editing").
      *>   python scripts/spec/cite.py --check 14.9.25.4 "When a signed numeric item is the
      *>   receiving item, the sign of the numeric value shall be represented in the receiving
      *>   operand."  ->  OK  §2023:14.9.25.4 GR6 1.  (General rules)
      *>   python scripts/spec/cite.py --check 14.9.25.4 "When an unsigned numeric item is the
      *>   receiving item, the absolute value of the sending value is used, and no operational sign
      *>   is generated for the receiving item."  ->  OK  §2023:14.9.25.4 GR6 1.  (General rules)
      *> (cite.py prints an APPROXIMATE rule path below two levels of nesting — the printed rule is
      *> 6) d) 2. a. / b., which is what the quoted text above pins.)
      *>
      *> ⛔ THE SIGN IS READ THROUGH AN EDITED ITEM, NEVER THROUGH A DISPLAY OF THE SIGNED ITEM.
      *> The representation of an operational sign on a USAGE DISPLAY item is an implementor
      *> determination (§2023:13.18.52, SIGN clause — the overpunch that move_group_overpunch pins), so a
      *> DISPLAY of a signed item would measure that choice and not this rule. PIC -999 is the
      *> standard's own instrument: §2023:13.18.40.5 GR5, fixed insertion editing, Table 8 "Results of
      *> fixed insertion editing" gives the editing symbol '-' the result "space" for a positive or
      *> zero value and the minus character for a negative value.
      *>   python scripts/spec/cite.py --check 13.18.40.5 "Table 8, Results of fixed insertion
      *>   editing, shows the character(s) produced by an editing sign control symbol, depending on
      *>   the value of the data item."  ->  OK  §2023:13.18.40.5 GR5  (Editing rules)
      *> The §2023:8.8.4.7 simple sign condition is the second, independent instrument: it "determines
      *> whether or not the algebraic value of an arithmetic expression is less than, greater than,
      *> or equal to zero", so it reads the stored VALUE rather than any rendering. Both are
      *> reported for each arm; a stored sign that failed to survive would break both.
      *>
      *> EXPECTED OUTPUT, derived line by line:
      *>   A-UNSIGNED-SENDER  rule a, second sentence: "If the sending operand is unsigned, the sign
      *>                      shall be positive." PIC 9(3) VALUE 456 -> PIC S9(3) is +456, and
      *>                      Table 8 renders a positive value's '-' position as a SPACE: [ 456].
      *>   A-POS             the same fact through the sign condition: T.
      *>   A-NEG-SENDER      rule a, first sentence: the sign of the numeric value (-123) shall be
      *>                      represented in the receiving operand, so PIC -999 shows [-123].
      *>   A-NEG             the same fact through the sign condition: T.
      *>   A-POS-SENDER      a SIGNED sender that is positive keeps its sign: +789 -> [ 789].
      *>   B-UNSIGNED-RCVR   rule b: PIC S9(3) VALUE -123 into PIC 9(3) uses the ABSOLUTE VALUE,
      *>                      so the unsigned receiver holds 123 and DISPLAYs [123].
      *>   B-EDITED          rule b's second half, "no operational sign is generated for the
      *>                      receiving item": re-edited through PIC -999 the value is positive, so
      *>                      Table 8 gives a space: [ 123]. A generated negative sign would show.
      *>   B-NEG             the sign condition on the unsigned receiver: F.
      *>   F-SIGNED /        the rule's own FLOAT arm. Its opening sentence is implementor latitude
      *>   F-UNSIGNED        ("the implementor specifies ... alignment of the data by decimal
      *>                      point"), so this fixture uses an INTEGRAL float value, -125, which is
      *>                      exactly representable in FLOAT-SHORT and whose alignment by decimal
      *>                      point is the same under any choice the implementor could make. What is
      *>                      pinned is only what rules a and b fix and latitude does not: the
      *>                      signed receiver shows [-125] and the unsigned receiver, by rule b's
      *>                      absolute value, shows [125].
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1MVSIGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-US   PIC 9(3)  VALUE 456.
       01 W-SN   PIC S9(3) VALUE -123.
       01 W-SP   PIC S9(3) VALUE +789.
       01 W-FL   USAGE FLOAT-SHORT.
       01 R-S1   PIC S9(3).
       01 R-S2   PIC S9(3).
       01 R-S3   PIC S9(3).
       01 R-SF   PIC S9(3).
       01 R-U1   PIC 9(3).
       01 R-UF   PIC 9(3).
       01 W-ED   PIC -999.
       PROCEDURE DIVISION.
       MAIN.
           MOVE W-US TO R-S1
           MOVE R-S1 TO W-ED
           DISPLAY "A-UNSIGNED-SENDER=[" W-ED "]"
           IF R-S1 IS POSITIVE
               DISPLAY "A-POS=T"
           ELSE
               DISPLAY "A-POS=F"
           END-IF
           MOVE W-SN TO R-S2
           MOVE R-S2 TO W-ED
           DISPLAY "A-NEG-SENDER=[" W-ED "]"
           IF R-S2 IS NEGATIVE
               DISPLAY "A-NEG=T"
           ELSE
               DISPLAY "A-NEG=F"
           END-IF
           MOVE W-SP TO R-S3
           MOVE R-S3 TO W-ED
           DISPLAY "A-POS-SENDER=[" W-ED "]"
           MOVE W-SN TO R-U1
           DISPLAY "B-UNSIGNED-RCVR=[" R-U1 "]"
           MOVE R-U1 TO W-ED
           DISPLAY "B-EDITED=[" W-ED "]"
           IF R-U1 IS NEGATIVE
               DISPLAY "B-NEG=T"
           ELSE
               DISPLAY "B-NEG=F"
           END-IF
           MOVE -125 TO W-FL
           MOVE W-FL TO R-SF
           MOVE R-SF TO W-ED
           DISPLAY "F-SIGNED=[" W-ED "]"
           MOVE W-FL TO R-UF
           DISPLAY "F-UNSIGNED=[" R-UF "]"
           GOBACK.
END PROGRAM L1MVSIGN.
*>--- test
*> id: pb442_numeric_edited_national_class
*> rules: [GR-14.9.25.4-7]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB442 - a numeric-edited item of USAGE NATIONAL is CLASS NATIONAL (8.5.2.1 Table 2:
      *> "Numeric-edited (if usage is national)"), so a figurative constant against it is national and
      *> two of them compare in the national program collating sequence.
      *>
      *> THE RULES, and every expected value below derived from them (no observation):
      *>  14.9.25.4 GR7 Table 17 - HIGH-VALUE / LOW-VALUE / QUOTE moved to a Numeric-edited receiver are
      *>    of category Alphanumeric "if usage is display" and National "if usage is national".
      *>  8.3.3.6.4 GR1 - a figurative constant "used in a context requiring national characters"
      *>    represents a national character value; GR7 - LOW-VALUE is the character with the lowest
      *>    ordinal position in the program collating sequence of its class.
      *>  12.3.7 - the ALPHABET clause below makes "2" the FIRST alphanumeric character, so the
      *>    alphanumeric LOW-VALUE is "2"; no national program collating sequence is specified, so the
      *>    national LOW-VALUE is the native one, which is not N"2".
      *>  8.8.4.2.9 - two operands of class national compare in the national program collating sequence
      *>    (native: "1" before "2"); 8.8.4.2.7 - two of class alphanumeric in the alphanumeric one ("2"
      *>    before "1").
      *>  Table 17's Numeric row is Alphanumeric whatever the usage, so LOW-VALUE moved to PIC 9 and to
      *>    PIC 9 USAGE NATIONAL is the alphanumeric "2", and an alphanumeric sender is moved to a numeric
      *>    receiver as an unsigned integer (14.9.25.4 GR6): both hold 2.
      *>  8.4.3.3.4 GR6 c) - a reference-modified numeric item of usage national is class and category
      *>    national, so MOVE SPACE TO NR9(1:1) stores a space in its first character position and leaves
      *>    the other two: NR9 shows " 23".
      *>  14.9.22 INSPECT - a figurative in TALLYING takes identifier-1's class; LOW-VALUE (national) occurs
      *>    nowhere in the national digits "22", so the tally is 0.
      *>
      *> WHY EACH LEG CAN FAIL: each one read the CATEGORY numeric-edited, whose class for usage display is
      *> alphanumeric, instead of the CLASS: the national receiver took the alphanumeric LOW-VALUE "2"
      *> (NEN-ALPHANUMERIC), the national pair collated by the alphanumeric sequence (NAT-ORDER-PCS), and
      *> INSPECT counted the two "2"s (TALLY-2); and a national numeric receiver had no character image, so
      *> the LOW-VALUE fill stopped the run unit and the slice store was lost (REFMOD-[123]).
      *>
      *> EDITIONS: 2002 - USAGE NATIONAL's introducing edition; 2014 behaves the same. At 2023 the MOVE of
      *> LOW-VALUE to a numeric-edited item is removed (14.9.25.3 SR5, COBOL0902).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB442NEN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. PB442HOST PROGRAM COLLATING SEQUENCE IS ALPHA1.
       SPECIAL-NAMES. ALPHABET ALPHA1 IS "2" "1".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NEN PIC Z9 USAGE NATIONAL.
       01 NED PIC Z9.
       01 NEN1 PIC Z9 USAGE NATIONAL.
       01 NEN2 PIC Z9 USAGE NATIONAL.
       01 NED1 PIC Z9.
       01 NED2 PIC Z9.
       01 NEN3 PIC Z9 USAGE NATIONAL.
       01 CNT PIC 9 VALUE 0.
       01 N9 PIC 9.
       01 NN9 PIC 9 USAGE NATIONAL.
       01 NR9 PIC 9(3) USAGE NATIONAL VALUE 123.
       PROCEDURE DIVISION.
       M.
           MOVE LOW-VALUE TO NEN
           IF NEN(1:1) = N"2"
               DISPLAY "NEN-ALPHANUMERIC"
           ELSE
               DISPLAY "NEN-NATIONAL"
           END-IF
           MOVE LOW-VALUE TO NED
           IF NED(1:1) = "2"
               DISPLAY "NED-ALPHANUMERIC"
           ELSE
               DISPLAY "NED-NATIONAL"
           END-IF
           MOVE 1 TO NEN1 NED1
           MOVE 2 TO NEN2 NED2
           IF NEN1 < NEN2
               DISPLAY "NAT-ORDER-NATIONAL"
           ELSE
               DISPLAY "NAT-ORDER-PCS"
           END-IF
           IF NED1 < NED2
               DISPLAY "DSP-ORDER-NATIVE"
           ELSE
               DISPLAY "DSP-ORDER-PCS"
           END-IF
           MOVE 22 TO NEN3
           INSPECT NEN3 TALLYING CNT FOR ALL LOW-VALUE
           DISPLAY "TALLY-" CNT
           MOVE LOW-VALUE TO N9 NN9
           DISPLAY "NUM-" N9 " " NN9
           MOVE SPACE TO NR9(1:1)
           DISPLAY "REFMOD-[" NR9 "]"
           GOBACK.
END PROGRAM PB442NEN.
*>--- test
*> id: pb3468_figurative_constant_receivers
*> rules: [GR-14.9.25.4-7, GR-14.9.25.4-6, GR-8.3.3.6.4-2, GR-8.3.3.6.4-4, SR-14.9.25.3-7]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB3468 - MOVE of a figurative constant to an alphanumeric, alphanumeric-edited, national,
      *> national-edited or boolean item. The expected lines are DERIVED from the rule text, never from a run.
      *>
      *> ISO 14.9.25.4 GR7 (Table 17): the figurative constant takes the category of the RECEIVER (an alphanumeric
      *>   receiver gets an alphanumeric ZERO, SPACE, QUOTE, HIGH-VALUE or LOW-VALUE; a national receiver gets a
      *>   national one; a boolean receiver gets a boolean ZERO); ALL literal keeps the category of the literal.
      *>   cite.py --check 14.9.25.4 "The category of figurative constants when used in the MOVE statement depends
      *>   on the category of the receiving operand" -> OK 14.9.25.4 7)
      *> ISO 8.3.3.6.4 GR2: the string is repeated character by character until it reaches the receiver's size,
      *>   then truncated; GR4: ZERO is the character '0', or the boolean character '0' for a boolean item.
      *>   cite.py --check 8.3.3.6.4 "the string of characters is repeated character by character until the size
      *>   of the resultant string is greater than or equal to the number of character positions" -> OK 8.3.3.6.4 2)
      *>   cite.py --check 8.3.3.6.4 "one or more of the boolean character '0'" -> OK 8.3.3.6.4 4)
      *> ISO 14.9.25.4 GR6: the move edits as the receiver's PICTURE says, and 13.18.40.5 rule 3 (simple insertion)
      *>   puts each insertion character in its own position, so the figurative constant's characters fill only the
      *>   DATA positions, left to right: the B of X(2)BX(2) and the slash of X(3)/X(3) are never overwritten.
      *>   cite.py --check 14.9.25.4 "along with any editing specified for, or de-editing implied by, the receiving
      *>   data item" -> OK 14.9.25.4 6)
      *>   cite.py --check 13.18.40.5 "Simple insertion editing results in the insertion character occupying the same
      *>   character position in the edited item as the associated symbol occupies in character-string-1"
      *>   -> OK 13.18.40.5 3)
      *> ISO 14.9.25.3 SR7: only a figurative constant whose characters are boolean characters moves to a boolean
      *>   item, so the boolean receivers B and BU take ZERO and ALL B"10" and nothing else here (the refused forms
      *>   are move-space-to-boolean).
      *>   cite.py --check 14.9.25.3 "Any figurative constant for which the associated character or characters are
      *>   not boolean characters shall not be moved to a boolean data item" -> OK 14.9.25.3 7)
      *>
      *> Why each line can fail: ALL "AB" into XE is the shape an implementation can get wrong by storing the repeated
      *>   string unedited (ABABA), which loses the inserted space; the HIGH-VALUE and LOW-VALUE lines fail when the
      *>   fill reaches an insertion position or stops short of a data position. The values of HIGH-VALUE and
      *>   LOW-VALUE are implementor-defined (8.3.3.6.4 GR6, GR7), so those lines print a verdict, not the character.
      *>
      *> EXPECTED OUTPUT (X is 5 positions, XE 5 with the insertion at 3, XS 7 with the insertion at 4, N 5, NE 5
      *>   with the insertion at 3, B and BU 5 boolean positions):
      *>   ZERO       X=00000  XE=00 00  XS=000/000  N=00000  NE=00 00  B=00000  BU=00000
      *>   SPACE      X=5 spaces  XE=5 spaces  XS=3 spaces, slash, 3 spaces  N=5 spaces  NE=5 spaces
      *>   QUOTE      X="""""  XE="" ""  XS="""/"""  N="""""  NE="" ""
      *>   ALL "AB"   X=ABABA  XE=AB AB  XS=ABA/BAB  N=ABABA  NE=AB AB
      *>   ALL B"10"  B=10101  BU=10101
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3468A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X  PIC X(5).
01 XE PIC X(2)BX(2).
01 XS PIC X(3)/X(3).
01 N  PIC N(5).
01 NE PIC N(2)BN(2).
01 B  PIC 1(5).
01 BU PIC 1(5) USAGE BIT.
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE ZERO TO X XE XS N NE B BU.
    DISPLAY "ZERO X=[" X "] XE=[" XE "] XS=[" XS "] B=[" B "] BU=[" BU "]".
    DISPLAY "ZERO N=[" N "] NE=[" NE "]".
    MOVE SPACE TO X XE XS N NE.
    DISPLAY "SPACE X=[" X "] XE=[" XE "] XS=[" XS "]".
    DISPLAY "SPACE N=[" N "] NE=[" NE "]".
    MOVE QUOTE TO X XE XS N NE.
    DISPLAY "QUOTE X=[" X "] XE=[" XE "] XS=[" XS "]".
    DISPLAY "QUOTE N=[" N "] NE=[" NE "]".
    MOVE ALL "AB" TO X XE XS N NE.
    DISPLAY "ALL-AB X=[" X "] XE=[" XE "] XS=[" XS "]".
    DISPLAY "ALL-AB N=[" N "] NE=[" NE "]".
    MOVE ALL B"10" TO B BU.
    DISPLAY "ALL-B10 B=[" B "] BU=[" BU "]".
    MOVE HIGH-VALUE TO X XE XS N.
    IF X = HIGH-VALUE
        DISPLAY "HIGH-VALUE X=filled"
    ELSE
        DISPLAY "HIGH-VALUE X=short"
    END-IF.
    IF XE (1:2) = HIGH-VALUE AND XE (3:1) = SPACE AND XE (4:2) = HIGH-VALUE
        DISPLAY "HIGH-VALUE XE=filled around the insertion"
    ELSE
        DISPLAY "HIGH-VALUE XE=wrong"
    END-IF.
    IF XS (1:3) = HIGH-VALUE AND XS (4:1) = "/" AND XS (5:3) = HIGH-VALUE
        DISPLAY "HIGH-VALUE XS=filled around the insertion"
    ELSE
        DISPLAY "HIGH-VALUE XS=wrong"
    END-IF.
    IF N = HIGH-VALUE
        DISPLAY "HIGH-VALUE N=filled"
    ELSE
        DISPLAY "HIGH-VALUE N=short"
    END-IF.
    MOVE LOW-VALUE TO X XE XS N.
    IF X = LOW-VALUE
        DISPLAY "LOW-VALUE X=filled"
    ELSE
        DISPLAY "LOW-VALUE X=short"
    END-IF.
    IF XE (1:2) = LOW-VALUE AND XE (3:1) = SPACE AND XE (4:2) = LOW-VALUE
        DISPLAY "LOW-VALUE XE=filled around the insertion"
    ELSE
        DISPLAY "LOW-VALUE XE=wrong"
    END-IF.
    IF XS (1:3) = LOW-VALUE AND XS (4:1) = "/" AND XS (5:3) = LOW-VALUE
        DISPLAY "LOW-VALUE XS=filled around the insertion"
    ELSE
        DISPLAY "LOW-VALUE XS=wrong"
    END-IF.
    IF N = LOW-VALUE
        DISPLAY "LOW-VALUE N=filled"
    ELSE
        DISPLAY "LOW-VALUE N=short"
    END-IF.
    GOBACK.
END PROGRAM PB3468A.
*>--- test
*> id: pb393_move_group_to_dynlen
*> rules: [GR-14.9.25.4-8]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB393. ISO 1989:2023 14.9.25.4 GR8: "If the sending or receiving item is a dynamic-length
      *> elementary item, the current content of the dynamic-length elementary item is moved or changed as
      *> specified in 8.5.1.10.4, Operations on dynamic-length elementary items." And 8.5.1.10.4: "If a
      *> dynamic-length elementary item is a receiving operand and is not reference-modified, the new value
      *> becomes the content of the item. The new length of the dynamic-length elementary item is determined by
      *> the length of new content", with "If the maximum length is reached, the value is truncated on the
      *> right as necessary."
      *> Neither operand is a variable-length GROUP here, so 14.9.25.3 SR9 and GR9 do not apply at all: the
      *> sender is a plain fixed group (14.9.25.4 GR4's group move) and the receiver is a bare dynamic-length
      *> item. A= the whole 5-character group image with the new length 5; B= the same image truncated on the
      *> right to the LIMIT 3, length 3.
      *> Before this fixture the ONE dynamic-length store lived in the MOVE conversion path, which only
      *> MoveKind.Convert reaches; a GROUP sender routes to the group-to-elementary renderer, which asked for a
      *> whole-group character image the receiver does not have and ABORTED the run unit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB393MVGDL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-G.
          05 F1 PIC X(3) VALUE "ABC".
          05 F2 PIC X(2) VALUE "DE".
       01 WS-D  PIC X DYNAMIC LENGTH.
       01 WS-D3 PIC X DYNAMIC LENGTH LIMIT IS 3.
       01 N2 PIC 9(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE WS-G TO WS-D.
           MOVE FUNCTION LENGTH (WS-D) TO N2.
           DISPLAY "A=[" WS-D "]" N2.
           MOVE WS-G TO WS-D3.
           MOVE FUNCTION LENGTH (WS-D3) TO N2.
           DISPLAY "B=[" WS-D3 "]" N2.
           GOBACK.
END PROGRAM PB393MVGDL.
*>--- test
*> id: pb3598-odo-bit-run-tail-variable-group-below-2014
*> rules: [GR-14.9.25.4-9]
*> portable: unverified
*>---
      *> The NEGATIVE below the introducing edition of conformance-suite/cases/14.9.25-MOVE/
      *> pb3598_odo_bit_run_tail_variable_group.  A variable-length group needs a dynamic-length item (DYNAMIC LENGTH, 8.5.1.10),
      *> a COBOL-2014 introduction, and the bit run needs USAGE BIT (2002), so below 2014 the group is refused at its DATA DIVISION
      *> entry by the edition gate (COBOL0900) and no variable-length group move exists.
      *> Witness for kb/Work PB3598.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3598VLGOLD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NN PIC 9.
       01 G1.
          05 D1 PIC X DYNAMIC LENGTH LIMIT 5.
          05 B1 PIC 1(2) USAGE BIT.
          05 T1 PIC 1(3) USAGE BIT OCCURS 1 TO 4 DEPENDING ON NN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO NN
           DISPLAY "[" G1 "]"
           STOP RUN.
