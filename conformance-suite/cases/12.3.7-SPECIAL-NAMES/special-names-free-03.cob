*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb101_alphabet_locale_pcs
*> rules: [GR-12.3.7.4-7, GR-14.6.6-4]
*> accept: [2002]
*> portable: unverified
*>---
      *> PB101 (kb/Work): `ALPHABET name IS LOCALE` (ISO 1989:2023 12.3.7.2, no locale-name-2 = the locale CURRENT
      *> at each use, 12.3.7.4 GR7e) as the PROGRAM COLLATING SEQUENCE. Alphanumeric relation conditions become
      *> LOCALE-BASED comparisons (8.8.4.2.7 / 8.8.4.2.11: trailing spaces truncated, no padding, then the LC_COLLATE
      *> algorithm - WiseOwl COBOL's derived CLDR/UCA engine; determination L11: the locale's tailoring at tertiary
      *> strength, non-ignorable). Under the NATIVE order "Zebra" < "apple" (0x5A < 0x61) and "Zebra" < "zebra"; under
      *> the locale order letters outrank case and accents: apple < Apple < zebra < Zebra, resume < resumE at level 3
      *> and resume < r-e-acute-... at level 2. The Format-2 table SORT and MAX take the same sequence (14.9.40 GR5b,
      *> 15.61); ORD/CHAR read its materialized positions (L7) and round-trip. Every assertion holds for EVERY CLDR
      *> locale (none depends on a tailoring), so the run is host-independent whatever WISEOWL_COBOL_USER_LOCALE says.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB101LC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X PROGRAM COLLATING SEQUENCE IS LOC.
       SPECIAL-NAMES.
           ALPHABET LOC IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-TBL.
          05 W-E PIC X(6) OCCURS 4 TIMES.
       01 W-I PIC 9.
       01 W-A PIC X(6) VALUE "apple".
       01 W-Z PIC X(6) VALUE "Zebra".
       01 W-R PIC X(6) VALUE "resume".
       01 W-M PIC X(6).
       01 W-O1 PIC 9(6).
       01 W-O2 PIC 9(6).
       01 W-O3 PIC 9(6).
       PROCEDURE DIVISION.
       MAIN.
           IF W-A < W-Z DISPLAY "apple < Zebra" ELSE DISPLAY "apple >= Zebra" END-IF.
           IF "zebra" < "Zebra" DISPLAY "zebra < Zebra" ELSE DISPLAY "zebra >= Zebra" END-IF.
           IF "apple" < "Apple" DISPLAY "apple < Apple" ELSE DISPLAY "apple >= Apple" END-IF.
           IF W-R < "resumE" DISPLAY "resume < resumE" ELSE DISPLAY "resume >= resumE" END-IF.
           IF W-R = "resume   " DISPLAY "trailing spaces ignored" ELSE DISPLAY "trailing spaces differ" END-IF.
           MOVE "Zebra" TO W-E(1).
           MOVE "apple" TO W-E(2).
           MOVE "zebra" TO W-E(3).
           MOVE "Apple" TO W-E(4).
           SORT W-E ASCENDING.
           PERFORM VARYING W-I FROM 1 BY 1 UNTIL W-I > 4
               DISPLAY "SORT" W-I "=" W-E(W-I)
           END-PERFORM.
           MOVE FUNCTION MAX("Zebra" "apple" "zebra") TO W-M.
           DISPLAY "MAX=" W-M.
           MOVE FUNCTION ORD("a") TO W-O1.
           MOVE FUNCTION ORD("A") TO W-O2.
           MOVE FUNCTION ORD("b") TO W-O3.
           IF W-O1 < W-O2 AND W-O2 < W-O3 DISPLAY "ORD a < A < b" ELSE DISPLAY "ORD order unexpected" END-IF.
           IF FUNCTION CHAR(FUNCTION ORD("Q")) = "Q" DISPLAY "CHAR round-trip OK" ELSE DISPLAY "CHAR round-trip FAILED" END-IF.
           GOBACK.
END PROGRAM PB101LC.
*>--- test
*> id: ca26_char_unicode_pcs
*> rules: [GR-12.3.7.4-7, RV-15.15.4-1, RV-15.70.4-1, FMT-15.70.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> CA26 (CONFORMANCE-FIX-QUEUE): the native alphanumeric REPERTOIRE is Unicode (UTF-16 code units) — the
      *> established design — so the alphanumeric program collating sequence has up to 0xFFFF positions (ISO §2023:15.15.3
      *> r1). Under a non-native PROGRAM COLLATING SEQUENCE the ALPHABET remaps only its Latin-1 domain (256 code
      *> units); a code unit BEYOND it keeps its NATIVE position (§2023:12.3.7 k)3 — unlisted characters follow the
      *> positioned set in native order). So CHAR(257) is the code unit at ordinal position 257 = U+0100 (no
      *> EC-ARGUMENT-FUNCTION), ORD round-trips it to 257, and U+0100 collates ABOVE every Latin-1 character —
      *> including CHAR(256) = X"FF" (the highest positioned character). Pre-fix the weights domain was masked to 8
      *> bits (& 0xFF): CHAR(257) yielded the §2023:15.3 one-space default and U+0100 aliased to X"00"'s low weight.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CA26.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. XX PROGRAM COLLATING SEQUENCE AL.
       SPECIAL-NAMES. ALPHABET AL IS "ZYXWVUTSRQPONMLKJIHGFEDCBA".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(5).
       01 P PIC X.
       01 R PIC X.
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION ORD(FUNCTION CHAR(257)) TO N.
           DISPLAY "ORD=" N.
           MOVE FUNCTION CHAR(257) TO P.
           MOVE FUNCTION CHAR(256) TO R.
           IF P > R DISPLAY "P-GT-R" ELSE DISPLAY "R-GT-P" END-IF.
           GOBACK.
END PROGRAM CA26.
*>--- test
*> id: l1_char_national_also_positions
*> rules: [GR-12.3.7.4-7, RV-15.16.4-2, DOC-A.1-22, DOC-A.1-90]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:15.16.4 RV2 FUNCTION CHAR-NATIONAL, quoted WHOLE because its three parts are not independent:
      *> "If more than one character has the same position in the national program collating sequence, the
      *> character returned is the first character defined for that character position. If the order of multiple
      *> characters having the same position is undefined, the implementor shall define which of those multiple
      *> characters is returned; for a given implementation, collating sequence, and ordinal position, every
      *> invocation of the CHAR-NATIONAL function shall return the same character."
      *> ⛔ THE THIRD PART IS SEMICOLON-JOINED TO THE SECOND, i.e. it rides the UNDEFINED-ORDER branch (and that
      *> branch is Annex A.1 item 22, already determined at CONFORMANCE.md §7). An ALSO phrase does NOT enter
      *> that branch: §2023:12.3.7.4 GR7k.6 DEFINES the order ("Literal-1 is the first character in the sequence of
      *> multiple characters defined at that ordinal position"), so sentence ONE governs and its answer is
      *> forced, not chosen. This golden therefore closes r2 on sentence one, and carries the determinism
      *> property as a check rather than a claim (see SAME below).
      *> Also §2023:15.16.3 AR2 - "The value of argument-1 shall be greater than zero and less than or equal to the
      *> number of positions in the national program collating sequence" - measured against the sequence THIS
      *> alphabet actually builds, which is NOT 65 536 because the ALSO members share one position.
      *>
      *> THE SIBLING IT MIRRORS. conformance:cases/12.3.7-SPECIAL-NAMES/pb59_char_representative already pins the ALPHANUMERIC twin of
      *> this rule (§2023:15.15.4 RV2) with the same highest-coded-literal-1 discriminator and the same bound pattern
      *> (`ALPHABET AL IS "C" ALSO "A" ALSO "B"` -> CH1 =[C], ORMAX=065534, OVER =DEFAULT). What was untested is
      *> the NATIONAL branch: no golden carries an ALSO phrase on a FOR NATIONAL alphabet, and the two branches
      *> are DIFFERENT runtime bodies - AlphanumericCollation over there, NationalCollation.CharAt here - so
      *> neither is evidence about the other. That two-arm shape is exactly what this file exists to close.
      *>
      *> THE SEQUENCE. §2023:12.3.7.4 GR7k.2: "The order in which the literals appear in the ALPHABET clause
      *> specifies, in ascending sequence, the ordinal number of the character within the collating sequence
      *> being specified" - so the ALSO group is ordinal position 1 and N"M" is ordinal position 2.
      *> §2023:12.3.7.4 GR7k.6, quoted whole so nothing is elided: "If the ALSO phrase is specified, the characters
      *> of the native character set specified by the value of literal-1 and literal-3 are assigned to the same
      *> ordinal position in the collating sequence being specified or in the character code set that is used to
      *> represent the data. Literal-1 is the first character in the sequence of multiple characters defined at
      *> that ordinal position." So C, A and B all sit at
      *> position 1 and C is the FIRST character defined there. LITERAL-1 IS THE HIGHEST-CODED MEMBER on
      *> purpose: an implementation returning the lowest code answers A, one returning the last-written member
      *> answers B, and both are ruled out by P1 below.
      *> §2023:12.3.7.4 GR7k.3: "Any characters of the native collating sequence that are not specified in the
      *> literal phrase shall assume a position in the collating sequence that is greater than that of the
      *> highest character specified in this literal phrase. The relative order within the set of these
      *> unspecified characters is unchanged from the native collating sequence." The native national character
      *> set is the 65 536 UTF-16 code units, one per character position (§2023:8.5.1.4; CONFORMANCE.md item 188), so
      *> the 65 532 unspecified units take positions 3 .. 65 534 in code order, U+FFFF last.
      *> TOTAL POSITIONS = 2 + 65 532 = 65 534, and §2023:15.16.3 AR2's window is 1 .. 65 534.
      *>
      *> WHY ORD OVER DISPLAY-OF IS THE ORACLE AND A RELATION IS NOT. C, A and B share a collating position, so
      *> the national relation condition (§2023:8.8.4.2.9) reports all three EQUAL - `N-X = N"A"` is true whichever
      *> one was returned, and FUNCTION ORD over a national argument reads the same weights (§2023:15.70.4 RV2).
      *> FUNCTION DISPLAY-OF is the character correspondence, not a collating sequence (§2023:15.26.4 RV1;
      *> CONFORMANCE.md item 33 - the total UTF-16 identity), and the ALPHANUMERIC program collating sequence
      *> here is NATIVE, so by §2023:15.70.4 RV1 ("If the class of argument-1 is alphabetic or alphanumeric, the
      *> returned value is the ordinal position of argument-1 in the current alphanumeric program collating
      *> sequence") read with §2023:15.70.1 ("The lowest ordinal position is 1"), ORD of the converted character is
      *> its code unit + 1: an encoding-immune identity oracle that no shared collating position can blur.
      *> C = U+0043 -> 68; M = U+004D -> 78; U+FFFF -> 65536; the national space U+0020 -> 33.
      *>
      *> P1     - r2 SENTENCE ONE, the discriminating leg: position 1 returns C (68), not A (66), not B (67).
      *> P2     - r1/k)2 control: position 2 is the second literal-phrase element, M (78).
      *> SAME   - r2's determinism tail, as a PRESENCE CHECK and NOT a discriminator, stated honestly: both call
      *>          sites pass the same literal and NationalCollation.CharAt is a pure array read, so this leg
      *>          cannot fail while P1 passes - and its clause rides the undefined-order branch this alphabet
      *>          never enters. It is carried because "every invocation of the CHAR-NATIONAL function shall
      *>          return the same character" is a rule of the standard that a golden closing r2 should be seen
      *>          to satisfy, and it becomes a
      *>          real discriminator the day the choice among a shared position's members stops being one
      *>          deterministic table read.
      *> LAST   - §2023:15.16.3 AR2 upper bound, INSIDE: 65 534 is the last position and holds U+FFFF (65536).
      *> OVER   - §2023:15.16.3 AR2 upper bound, OUTSIDE: 65 535 exceeds the 65 534 positions this sequence has, so
      *>          §2023:15.3 sets EC-ARGUMENT-FUNCTION and, checking being disabled, "the implementor defines the
      *>          result of the function reference" (Annex A.1 item 90). WiseOwl COBOL's determination is the ZERO
      *>          VALUE OF THE RETURNED TYPE - one national space for CHAR-NATIONAL - recorded at
      *>          CONFORMANCE.md §7 item 90, so 33. The load-bearing half is that it is NOT 65535: the bound
      *>          tracks the sequence, and a hardcoded 65 536 ceiling would answer 65535 here.
      *> ZERO   - §2023:15.16.3 AR2 lower bound: 0 is not greater than zero, same item-90 default, 33.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1CNALSO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. GENERIC-BOX
           PROGRAM COLLATING SEQUENCE
               FOR ALPHANUMERIC IS STD-SEQ
               FOR NATIONAL IS DUP-NAT.
       SPECIAL-NAMES.
           ALPHABET STD-SEQ IS NATIVE
           ALPHABET DUP-NAT FOR NATIONAL IS N"C" ALSO N"A" ALSO N"B", N"M".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N-X    PIC N.
       01 N-Y    PIC N.
       01 A-X    PIC X.
       01 A-Y    PIC X.
       01 ORD-R  PIC 9(5).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION CHAR-NATIONAL(1) TO N-X.
           MOVE FUNCTION DISPLAY-OF(N-X) TO A-X.
           COMPUTE ORD-R = FUNCTION ORD(A-X).
           DISPLAY "P1=" ORD-R.
           MOVE FUNCTION CHAR-NATIONAL(2) TO N-Y.
           MOVE FUNCTION DISPLAY-OF(N-Y) TO A-Y.
           COMPUTE ORD-R = FUNCTION ORD(A-Y).
           DISPLAY "P2=" ORD-R.
           MOVE FUNCTION CHAR-NATIONAL(1) TO N-Y.
           MOVE FUNCTION DISPLAY-OF(N-Y) TO A-Y.
           IF A-X = A-Y DISPLAY "SAME=YES" ELSE DISPLAY "SAME=NO" END-IF.
           MOVE FUNCTION CHAR-NATIONAL(65534) TO N-X.
           MOVE FUNCTION DISPLAY-OF(N-X) TO A-X.
           COMPUTE ORD-R = FUNCTION ORD(A-X).
           DISPLAY "LAST=" ORD-R.
           MOVE FUNCTION CHAR-NATIONAL(65535) TO N-X.
           MOVE FUNCTION DISPLAY-OF(N-X) TO A-X.
           COMPUTE ORD-R = FUNCTION ORD(A-X).
           DISPLAY "OVER=" ORD-R.
           MOVE FUNCTION CHAR-NATIONAL(0) TO N-X.
           MOVE FUNCTION DISPLAY-OF(N-X) TO A-X.
           COMPUTE ORD-R = FUNCTION ORD(A-X).
           DISPLAY "ZERO=" ORD-R.
           GOBACK.
END PROGRAM L1CNALSO.
*>--- test
*> id: pb110_code_set_identity
*> rules: [GR-12.3.7.4-7, SR-13.18.13.3-1, SR-13.18.13.3-3, GR-13.18.13.4-1, GR-13.18.13.4-2, GR-13.18.13.4-7, FMT-13.18.13.2, DOC-A.1-187]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 13.18.13 CODE-SET (kb/Work PB110 - the clause parsed as the '85 one-name form and was read by NOTHING;
      *> the 2002 FOR format was a parse error). GR2: on OPEN the on-medium coded character set is the one referenced
      *> by alphabet-name-1; GR7 c (12.3.7.4) makes STANDARD-1's correspondence to the native set the IDENTITY on the
      *> ISO 646 characters, so the conversion is the identity and the round trip is byte-exact - the CLAIMED case
      *> (CONFORMANCE.md section 2 row 27; an alphabet whose on-medium representation would differ is the documented
      *> A.3 item 27 non-support, COBOL1672 - negative pb110-code-set-nonidentity). SR1 is checked (a FOR NATIONAL
      *> alphabet here is 1672; a LOCALE alphabet is 1669 - negative pb110-code-set-locale-alphabet).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB110CS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET STD IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb110cs.dat"
           ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 CODE-SET IS STD.
       01  R1              PIC X(6).
       WORKING-STORAGE SECTION.
       01  DONE            PIC X VALUE "N".
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           MOVE "HELLO!" TO R1
           WRITE R1
           CLOSE F1
           OPEN INPUT F1
           READ F1 AT END MOVE "Y" TO DONE END-READ
           DISPLAY "R1=[" R1 "]"
           DISPLAY "DONE=" DONE
           CLOSE F1
           GOBACK.
END PROGRAM PB110CS.
*>--- test
*> id: pb1093_alphabet_high_value_tail
*> rules: [GR-12.3.7.4-8, GR-12.3.7.4-10]
*> accept: [2002, 2023]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1093AL.
      *> kb/Work PB1093 (owner decision R52) - A SPECIAL-NAMES
      *> HIGH-VALUE IS THE HIGHEST CHARACTER OF THE NATIVE SEQUENCE,
      *> U+FFFF (§2023:12.3.7.4 GR10: "When specified as literals in the
      *> SPECIAL-NAMES paragraph, the figurative constants HIGH-VALUE
      *> and LOW-VALUE are associated with those characters having the
      *> highest and lowest positions ... in the native alphanumeric
      *> collating sequence"). SO "ALPHABET AL IS HIGH-VALUE "B" "A""
      *> PUTS U+FFFF AT POSITION 1, "B" AT 2, "A" AT 3, AND EVERY OTHER
      *> NATIVE CHARACTER AFTER THEM IN NATIVE ORDER (GR7 k3).
      *> WHY EACH LEG CAN FAIL:
      *>  FF     - THE LITERAL "ÿ" (U+00FF) IS IN THE TAIL, ABOVE "A" (IT SORTED
      *>           FIRST WHEN THE PIN MADE IT HIGH-VALUE).
      *>  ORDFF  - ITS ORDINAL: 3 SPECIFIED + 253 TAIL CHARACTERS
      *>           BELOW IT (U+0000..U+00FE LESS "A" AND "B") + 1 = 257.
      *>  XFF    - THE LITERAL X"FF" IS THE BYTE 0xFF, U+FFFF (THE STORAGE-BYTE
      *>           LAW, KB/WORK PB2919): THE SAME CHARACTER AS HIGH-VALUE,
      *>           AT POSITION 1, SO IT IS BELOW "A".
      *>  LV     - THE RUNTIME LOW-VALUE IS THE CHARACTER AT THE LOWEST
      *>           POSITION (GR9) - U+FFFF, ORDINAL 1.
      *>  HV     - THE RUNTIME HIGH-VALUE IS THE CHARACTER AT THE
      *>           HIGHEST POSITION (GR8), THE LAST TAIL CHARACTER,
      *>           U+FFFE: ORDINAL 65536.
      *>  WIDE   - U+0100 ("Ā") IS BELOW THAT HIGH-VALUE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X PROGRAM COLLATING SEQUENCE IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS HIGH-VALUE "B" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       01 Y PIC X.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "ÿ" TO X.
           IF X < "A" DISPLAY "FF=LT-A" ELSE DISPLAY "FF=GT-A" END-IF.
           DISPLAY "ORDFF=" FUNCTION ORD(X).
           MOVE X"FF" TO Y.
           IF Y < "A" DISPLAY "XFF=LT-A" ELSE DISPLAY "XFF=GT-A" END-IF.
           DISPLAY "ORDXFF=" FUNCTION ORD(Y).
           MOVE LOW-VALUE TO Y.
           DISPLAY "LV=" FUNCTION ORD(Y).
           MOVE HIGH-VALUE TO Y.
           DISPLAY "HV=" FUNCTION ORD(Y).
           MOVE "Ā" TO X.
           IF X > Y DISPLAY "WIDE=GT-HV" ELSE DISPLAY "WIDE=LE-HV"
           END-IF.
           GOBACK.
END PROGRAM PB1093AL.
*>--- test
*> id: pb3218-alphabet-zero-length-concatenation
*> rules: [SR-12.3.7.3-11]
*> portable: unverified
*>---
*> kb/Work PB3218 - ISO 12.3.7.3 SR11: "Literal-1, literal-2, literal-3, literal-4, literal-5, literal-6, and
*> literal-9 shall specify neither a symbolic-character figurative constant nor a zero-length literal."
*> 8.8.3.3 GR2: when both operands of a concatenation are zero-length literals its value is a zero-length
*> literal, and GR3 makes it usable anywhere a literal of that class may be used, so the operand of this
*> ALPHABET entry is the zero-length literal SR11 bars although neither token is written as one operand of
*> length zero.  It compiled clean (the screen tested the raw tokens), while the LOCALE clause refused the
*> same operand.  Expected: COBOL1906 naming SR11.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3218-AZ.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET AZ IS "" & "".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X.
PROCEDURE DIVISION.
    STOP RUN.
*>--- test
*> id: pb3218-class-through-zero-length-concatenation
*> rules: [SR-12.3.7.3-11]
*> portable: unverified
*>---
*> kb/Work PB3218 - ISO 12.3.7.3 SR11 for literal-6, the THROUGH operand of a CLASS entry: "A" THRU "" & ""
*> ends the range at the zero-length literal 8.8.3.3 GR2 folds the concatenation to, which SR11 bars.
*> Expected: COBOL1671 naming SR11.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3218-CT.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CLASS CT IS "A" THRU "" & "".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X VALUE "A".
PROCEDURE DIVISION.
    IF X IS CT DISPLAY "IN" END-IF
    STOP RUN.
*>--- test
*> id: pb3218-class-zero-length-concatenation
*> rules: [SR-12.3.7.3-11]
*> portable: unverified
*>---
*> kb/Work PB3218 - ISO 12.3.7.3 SR11: literal-5 and literal-6 shall not be a zero-length literal, and
*> 8.8.3.3 GR2/GR3 make "" & "" a zero-length literal usable wherever a literal of its class may be.  The
*> CLASS clause compiled it clean and ran on an empty class (IF X IS CZ took the false branch).
*> Expected: COBOL1671 naming SR11.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3218-CZ.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CLASS CZ IS "" & "".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X VALUE "A".
PROCEDURE DIVISION.
    IF X IS CZ DISPLAY "IN" END-IF
    STOP RUN.
*>--- test
*> id: pb1091-alphabet-ordinal-beyond-int32
*> rules: [SR-12.3.7.3-14]
*> portable: unverified
*>---
      *> ISO 12.3.7.3 SR14 b1 (cite.py --check 12.3.7.3 "Each numeric literal
      *> shall be an unsigned integer and shall have a value within the range
      *> of one through the maximum number of characters in the native
      *> alphanumeric character set" -> OK 12.3.7.3 14) 1.). The native set has
      *> 65,536 characters, so the ordinal 99999999999 does not exist in it.
      *>
      *> kb/Work PB1091: the literal-phrase decoder asked int.TryParse for the
      *> ordinal, so an integer too long for a 32-bit int was "not an integer"
      *> and fell to the noninteger-literal CLASS rule (SR14 b2) - a diagnostic
      *> false about the source. The ordinal has one reader now, and the .err
      *> pins the ORDINAL rule's own diagnostic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1091ALPHA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AX IS 99999999999.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FILLER PIC X.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE".
           STOP RUN.
*>--- test
*> id: pb770-alphabet-duplicate-character
*> rules: [SR-12.3.7.3-14]
*> portable: unverified
*>---
      *> ISO 12.3.7.3 SR14 a: "A given character shall not be specified more than once in that ALPHABET
      *> clause." 'A' is already inside "A" THROUGH "Z", so this phrase specifies it twice. Both the
      *> alphanumeric and the national arm carried a `// SR14a duplicate - first wins (diagnostic later)`
      *> comment at the assignment and silently kept the first occurrence (kb/Work PB770 leg a). "First wins"
      *> survives only as the RECOVERY posture, so the rest of the program still binds; it is not the answer.
      *> (The CROSS-NOTATION duplicate - x'41' against 'A' - is pinned by pb770-alphabet-syn-definition-1849,
      *> which needs the 2002+ hexadecimal literal format.)
     
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB770ALPHABETDUPLICA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET TESTME IS "A" THROUGH "Z", "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FILLER PIC X.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE".
           STOP RUN.
*>--- test
*> id: pb770-alphabet-multichar-thru-operand
*> rules: [SR-12.3.7.3-14]
*> portable: unverified
*>---
      *> ISO 12.3.7.3 SR14 b3: "Each alphanumeric literal, when a THROUGH or ALSO phrase is specified, shall be
      *> one character in length." Before kb/Work PB770 the alphanumeric arm GUARDED the range expansion with a
      *> length test and then `continue`d, so the whole entry vanished from the table with NO diagnostic - a
      *> silently different collating sequence, where the national twin already raised its own error.
     
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB770ALPHABETMULTICH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALF IS "AB" THRU "C".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FILLER PIC X.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE".
           STOP RUN.
*>--- test
*> id: pb770-alphabet-national-duplicate
*> rules: [SR-12.3.7.3-14]
*> portable: unverified
*>---
      *> The NATIONAL arm of the same rule (ISO 12.3.7.3 SR14 a, which is stated once for both classes):
      *> N"B" appears in the ALSO group and again as the next operand. The national arm carried the identical
      *> `// SR14a duplicate - first wins` deferral, so BOTH arms accepted this (kb/Work PB770). One builder
      *> now serves both, and this golden is what proves the shared rule reaches the national side too.
     
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB770ALPHABETNATIONA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NDUP FOR NATIONAL IS N"A" ALSO N"B", N"B".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FILLER PIC X.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE".
           STOP RUN.
