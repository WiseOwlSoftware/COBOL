*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb314_find_string_overlapping_matches
*> rules: [RV-15.37.4-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB314 -- FIND-STRING counts OVERLAPPING matches.
      *>   python scripts/spec/cite.py --check 15.37.4 "the character
      *>   position of the first occurrence where the string
      *>   represented by argument-2 matches a substring within
      *>   argument-1"                          -> OK  §2023:15.37.4 RV1
      *>   python scripts/spec/cite.py --check 15.37.4 "argument-3
      *>   represents the number of matches to ignore before
      *>   determining the character position that shall be
      *>   returned"                            -> OK  §2023:15.37.4 RV2
      *>   python scripts/spec/cite.py --check 15.37.4 "If no match is
      *>   found, the function shall return zero" -> OK  §2023:15.37.4 RV3
      *> DETERMINATION (docs/CONFORMANCE.md "DETERMINATION -- FIND-STRING
      *> counts overlapping matches"): §2023:15.37.4 states no consumption or
      *> resumption rule, unlike SUBSTITUTE's §2023:15.87.4 RV3 ("...plus the
      *> length of argument-2"), so every character POSITION at which
      *> argument-2 equals a substring of argument-1 is a match, whether
      *> or not it overlaps the one before. GnuCOBOL 3.2 lists
      *> FIND-STRING as not implemented, so rule 1's precedence has no
      *> dialect to consult.
      *> DERIVATION. H = "AAAAA" (5 characters), N = "AA": N matches at
      *> positions 1, 2, 3 and 4 (overlapping); a non-overlapping
      *> reading would find only 1 and 3.
      *>   no LAST, no argument-3         first match                  1
      *>   LAST                           last match                   4
      *>   argument-3 = 1                 ignore 1 -> the 2nd match    2
      *>   argument-3 = 2                 ignore 2 -> the 3rd match    3
      *>   LAST, argument-3 = 1           ignore the last -> the 3rd   3
      *>   argument-3 = 4                 ignore all four -> r3        0
      *> The literal form: "AAAA" has matches at 1, 2, 3, so ("AAAA" "AA" 2)
      *> ignores two and returns the third, 3 (a non-overlapping reading
      *> would have matches 1 and 3 only and return 0).
      *> ANYCASE (r4): "aAaAa" matches "AA" at 1..4 when case is folded,
      *> so LAST ANYCASE is 4.
      *> Fails if the function advances by len(argument-2) after a match.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB314FSO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 H  PIC X(5) VALUE "AAAAA".
       01 H2 PIC X(5) VALUE "aAaAa".
       01 N  PIC X(2) VALUE "AA".
       01 P  PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION FIND-STRING(H N) TO P.
           DISPLAY "FIRST=" P.
           MOVE FUNCTION FIND-STRING(H N LAST) TO P.
           DISPLAY "LAST=" P.
           MOVE FUNCTION FIND-STRING(H N 1) TO P.
           DISPLAY "SKIP1=" P.
           MOVE FUNCTION FIND-STRING(H N 2) TO P.
           DISPLAY "SKIP2=" P.
           MOVE FUNCTION FIND-STRING(H N LAST 1) TO P.
           DISPLAY "LAST-SKIP1=" P.
           MOVE FUNCTION FIND-STRING(H N 4) TO P.
           DISPLAY "SKIP4=" P.
           MOVE FUNCTION FIND-STRING("AAAA" "AA" 2) TO P.
           DISPLAY "LIT-SKIP2=" P.
           MOVE FUNCTION FIND-STRING(H2 N LAST ANYCASE) TO P.
           DISPLAY "ANYCASE-LAST=" P.
           GOBACK.
       END PROGRAM PB314FSO.
*>--- test
*> id: find_string
*> rules: [RV-15.37.4-1, RV-15.37.4-2, RV-15.37.4-3, RV-15.37.4-4]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:15.37 FIND-STRING — the 1-based position of argument-2 within argument-1. Default: the FIRST
      *> occurrence; LAST (rule 1) the last; [START AFTER] argument-3 (rule 2) ignores that many matches first;
      *> ANYCASE (rule 4) folds case. No match / zero-length argument returns 0 (rules 3, 5). HAY = "ABCABCABC"
      *> has "ABC" at non-overlapping positions 1, 4, 7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTRFIND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-HAY  PIC X(9)  VALUE "ABCABCABC".
       01 WS-NDL  PIC X(3)  VALUE "ABC".
       01 WS-TXT  PIC X(11) VALUE "Hello World".
       01 WS-P    PIC 9.
       01 WS-BIG  PIC 9(19) VALUE 9999999999999999999.
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION FIND-STRING(WS-HAY WS-NDL) TO WS-P.
           DISPLAY "FIRST=" WS-P.
           MOVE FUNCTION FIND-STRING(WS-HAY WS-NDL LAST) TO WS-P.
           DISPLAY "LAST=" WS-P.
           MOVE FUNCTION FIND-STRING(WS-HAY WS-NDL START AFTER 1) TO WS-P.
           DISPLAY "SKIP1=" WS-P.
           MOVE FUNCTION FIND-STRING(WS-HAY WS-NDL LAST START AFTER 1) TO WS-P.
           DISPLAY "LASTSKIP1=" WS-P.
           MOVE FUNCTION FIND-STRING(WS-TXT "WORLD" ANYCASE) TO WS-P.
           DISPLAY "ANYCASE=" WS-P.
           MOVE FUNCTION FIND-STRING(WS-TXT "WORLD") TO WS-P.
           DISPLAY "CASED=" WS-P.
           MOVE FUNCTION FIND-STRING(WS-HAY "ZZZ") TO WS-P.
           DISPLAY "NONE=" WS-P.
      *> ARGUMENT-3 IS TOTAL (kb/Work PB254). ISO §2023:15.37.3 AR3 is the whole argument rule —
      *> "argument-3 shall be an integer data item or integer literal" — and places NO
      *> constraint on the value, while §2023:15.37.4 RV2/r3 answer for every integer: ignore that
      *> many matches, and if none is left return zero. So a value beyond the long the body
      *> once took is CONFORMING source and must reach rule 2 intact.
      *> EXHAUST3 — the in-range boundary: HAY has matches at 1, 4 and 7, so ignoring 3 of
      *> them leaves none and rule 3 answers 0.
           MOVE FUNCTION FIND-STRING(WS-HAY WS-NDL START AFTER 3)
               TO WS-P.
           DISPLAY "EXHAUST3=" WS-P.
      *> WIDESKIP / WIDELASTSKIP — a 19-digit LITERAL and a 19-digit DATA ITEM, both above
      *> 9 223 372 036 854 775 807. Rule 2 ignores every match, rule 3 returns 0. Before
      *> PB254 the §2023:15.3 narrowing landing substituted its checking-off default 0 for the
      *> ARGUMENT — "ignore no matches" — and the function answered 1, and 7 under LAST.
           MOVE FUNCTION FIND-STRING(WS-HAY WS-NDL START AFTER
               9999999999999999999) TO WS-P.
           DISPLAY "WIDESKIP=" WS-P.
           MOVE FUNCTION FIND-STRING(WS-HAY WS-NDL LAST START AFTER
               WS-BIG) TO WS-P.
           DISPLAY "WIDELASTSKIP=" WS-P.
           GOBACK.
       END PROGRAM INTRFIND.
*>--- test
*> id: find_string_skip_domain
*> rules: [RV-15.37.4-2]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:15.37.4 RV2 — "If argument-3 is specified, argument-3 represents the number of matches
      *> to ignore before determining the character position that shall be returned." — beyond the small
      *> values every earlier case uses, up to the 18-digit reach this program registers.
      *>
      *> H = "ABCABCABC", ND = "ABC": H(i:3) equals "ABC" at i = 1, 4, 7. Occurrences: {1, 4, 7}.
      *> r2 removes argument-3 of them from consideration BEFORE r1 determines which position is
      *> returned, so in the default direction argument-3 = k returns the (k+1)th occurrence, and under
      *> LAST it returns the (k+1)th occurrence counting from the end. When argument-3 is at least the
      *> number of occurrences, nothing is left to determine and rule 3 ("If no match is found, the
      *> function shall return zero") gives zero.
      *>
      *> An integer data item can carry values far beyond 32 bits — PIC 9(18) reaches
      *> 999999999999999999 — and r2 puts NO ceiling on argument-3, so the comparison against the
      *> occurrence count is a comparison of the FULL integer value. 4294967296 is 2**32, whose low 32
      *> bits are zero: under a 32-bit narrowing it would read as "ignore 0 matches" and return 1,
      *> which r2 and r3 forbid. BIG32 / BIGLIT / BIGC5 / BIG18 pin that across the argument shapes
      *> r3 admits (a display integer item, an integer literal, a binary integer item) and across the
      *> phrases r1 and r4 add. BIGC5 carries 2**32 + 1, not 2**32 + 3: a value whose low 32 bits are 3
      *> already exceeds the three occurrences, so it would return zero under a narrowed reading too and
      *> would pin the COMP-5 carrier without discriminating the narrowing. Low 32 bits of 1 would return
      *> the second occurrence, 4.
      *> SKIP0 and SKIP2 are the population guard: r2 with a value IN range still returns a position.
      *>
      *> The reach ABOVE 2**63 is deliberately not written here, and no claim is made about it.
      *> §2023:15.37.3 AR3 puts no ceiling on argument-3's VALUE, so such an argument-3 is a legal argument and
      *> r2/r3 would require zero for it; what this compiler does there has NOT been measured, so nothing
      *> in this file or its report asserts it. Whoever measures it adds the lines here.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1FSSKIP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 H     PIC X(9) VALUE "ABCABCABC".
       01 ND    PIC X(3) VALUE "ABC".
       01 B32   PIC 9(18) VALUE 4294967296.
       01 B18   PIC 9(18) VALUE 999999999999999999.
       01 BC5   PIC 9(18) COMP-5 VALUE 4294967297.
       01 P     PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
      *> In range: ignore 0 of {1,4,7} leaves the first at 1; ignore 2 leaves the third at 7.
           MOVE FUNCTION FIND-STRING(H ND 0) TO P.
           DISPLAY "SKIP0=" P.
           MOVE FUNCTION FIND-STRING(H ND 2) TO P.
           DISPLAY "SKIP2=" P.
      *> Exactly exhausted: ignoring 3 of 3 leaves no match, so rule 3 applies.
           MOVE FUNCTION FIND-STRING(H ND 3) TO P.
           DISPLAY "SKIP3=" P.
      *> The same two boundaries under LAST: ignoring the trailing 2 of {1,4,7} leaves 1; ignoring 3
      *> leaves nothing.
           MOVE FUNCTION FIND-STRING(H ND LAST 2) TO P.
           DISPLAY "LAST2=" P.
           MOVE FUNCTION FIND-STRING(H ND LAST 3) TO P.
           DISPLAY "LAST3=" P.
      *> Beyond 32 bits, as an integer DATA ITEM (r3's first species): 2**32 and the largest 18-digit
      *> value both exceed 3, so every occurrence is ignored and rule 3 gives zero.
           MOVE FUNCTION FIND-STRING(H ND B32) TO P.
           DISPLAY "BIG32=" P.
           MOVE FUNCTION FIND-STRING(H ND B18) TO P.
           DISPLAY "BIG18=" P.
      *> The same value carried in a BINARY integer item — r3 constrains the item's class, not its
      *> usage, so the answer may not depend on the carrier.
           MOVE FUNCTION FIND-STRING(H ND BC5) TO P.
           DISPLAY "BIGC5=" P.
      *> Beyond 32 bits as an integer LITERAL (r3's second species).
           MOVE FUNCTION FIND-STRING(H ND 4294967296) TO P.
           DISPLAY "BIGLIT=" P.
      *> And with the other phrases written, which change WHICH occurrence r1 would choose but not
      *> that r2 has already removed all of them.
           MOVE FUNCTION FIND-STRING(H ND LAST B32) TO P.
           DISPLAY "LASTBIG=" P.
           MOVE FUNCTION FIND-STRING(H ND B32 ANYCASE) TO P.
           DISPLAY "BIGANY=" P.
           GOBACK.
       END PROGRAM L1FSSKIP.
*>--- test
*> id: find_string_zero_length
*> rules: [RV-15.37.4-5]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> ISO §2023:15.37.4 RV5 — "If argument-1 or argument-2 is of zero length, the function shall
      *> return zero." — plus the degenerate reach of rule 3 ("If no match is found, the function
      *> shall return zero") where argument-2 is LONGER than argument-1 and the scan has no position
      *> to start from.
      *>
      *> A zero-length operand is legal here and its result is DEFINED, not diagnosed: §2023:8.3.3.1 makes
      *> `""` a zero-length literal ("If the opening and closing delimiters are contiguous, the length
      *> of the literal is zero, and it is known as a zero-length literal"), §2023:15.37.3 states no
      *> prohibition on one — unlike §2023:15.59.3 AR3, §2023:15.63.3 AR3, §2023:15.66.3 AR3, §2023:15.71.3 AR2 and §2023:15.72.3 AR2,
      *> which each read "Argument-1 shall not be a zero-length literal.", and §2023:15.85.3 AR4, which reads
      *> "Neither argument-1 nor argument-2 shall be a zero-length literal." — and r5 gives the answer.
      *> So every Z line below must COMPILE and return zero.
      *>
      *> r5's subject is "argument-1 or argument-2", which §2023:15.37.3 AR1 defines as "a data item or
      *> literal", and §2023:8.5.4 (Zero-length items) lists nine ways to BE one — eight of them DATA
      *> ITEMS, whose length is a RUN-TIME fact rather than a compile-time constant. A file of
      *> zero-length LITERALS alone would leave that whole half unreached, so three species are
      *> written: the zero-length literal (§2023:8.5.4 GR8 — Z1..Z6), a group containing only an
      *> occurs-depending table whose current number of occurrences is zero (item 1 — ZG1/ZG2, whose
      *> extent is set at run time by MOVE 0 TO ZN), and a reference-modified item that has resolved
      *> to a length of zero under >>REF-MOD-ZERO-LENGTH (item 9 — ZR1/ZR2).
      *> ZN is declared OUTSIDE ZG on purpose: that is the arm of §2023:13.18.38.4 GR8a which states the
      *> consequence outright — "If the data item referenced by data-name-1 is outside the group, only
      *> that part of the table area that is specified by the value of the data item referenced by
      *> data-name-1 at the start of the operation will be used. If there are no elementary data items
      *> defined between the data description entry of the group data item and the definition of the
      *> table ... and the value ... at the start of the operation is zero, the group data item is a
      *> zero-length item." ZT is ZG's only subordinate, so nothing stands between them.
      *>
      *> r5 is unconditional: it names no phrase and no exception, so Z4 (LAST, START AFTER 1 and
      *> ANYCASE all written over a zero-length argument-2) is zero for the same reason as Z2.
      *> POPULATION GUARDS — a file whose every expected value is zero can pass for the wrong reason,
      *> so each species is paired with a reach that is NOT zero-length and must answer non-zero:
      *> CTRL / NCTRL use the same alphanumeric and national items over non-zero-length operands, and
      *> ZGCTRL is the SAME ODO group read at its full three-occurrence extent, so a run that read a
      *> stale or fixed extent instead of a zero one would answer 2 at ZG1 and 1 at ZG2, not 0.
       >>REF-MOD-ZERO-LENGTH ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1FSZERO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 H  PIC X(9) VALUE "ABCABCABC".
       01 ND PIC X(3) VALUE "ABC".
       01 NH PIC N(9) VALUE N"ABCABCABC".
       01 NN PIC N(3) VALUE N"ABC".
       01 ZN PIC 9 VALUE 0.
       01 ZG.
          05 ZT OCCURS 0 TO 3 TIMES DEPENDING ON ZN PIC X.
       01 P  PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
      *> The population guard — these are NOT zero-length, so §2023:15.37.4 RV1 applies: "BC" first at 2,
      *> and the national "ABC" first at 1.
           MOVE FUNCTION FIND-STRING(H "BC") TO P.
           DISPLAY "CTRL=" P.
           MOVE FUNCTION FIND-STRING(NH NN) TO P.
           DISPLAY "NCTRL=" P.
      *> r5, argument-1 of zero length.
           MOVE FUNCTION FIND-STRING("" "A") TO P.
           DISPLAY "Z1=" P.
      *> r5, argument-2 of zero length.
           MOVE FUNCTION FIND-STRING(H "") TO P.
           DISPLAY "Z2=" P.
      *> r5, BOTH of zero length — the rule's "or" is satisfied twice over.
           MOVE FUNCTION FIND-STRING("" "") TO P.
           DISPLAY "Z3=" P.
      *> r5 with every optional element of §2023:15.37.2 written: the rule states no exception for LAST,
      *> argument-3 or ANYCASE, so the result is still zero.
           MOVE FUNCTION FIND-STRING(H "" LAST START AFTER 1 ANYCASE)
               TO P.
           DISPLAY "Z4=" P.
      *> r5 in the NATIONAL class: a zero-length national literal (§2023:8.3.3.1 covers national literals
      *> in the same sentence) on each side in turn.
           MOVE FUNCTION FIND-STRING(NH N"") TO P.
           DISPLAY "Z5=" P.
           MOVE FUNCTION FIND-STRING(N"" NN) TO P.
           DISPLAY "Z6=" P.
      *> r5 over a zero-length DATA ITEM (§2023:8.5.4 GR1: a group containing only an occurs-depending
      *> table with zero occurrences). ZGCTRL first reads the SAME group at its full extent — the
      *> three characters "ABC", in which "BC" starts at 2 — so the two zero answers below are known
      *> to come from the extent going to zero and not from the group never being read at all.
           MOVE 3 TO ZN.
           MOVE "A" TO ZT(1).
           MOVE "B" TO ZT(2).
           MOVE "C" TO ZT(3).
           MOVE FUNCTION FIND-STRING(ZG "BC") TO P.
           DISPLAY "ZGCTRL=" P.
           MOVE 0 TO ZN.
           MOVE FUNCTION FIND-STRING(ZG "BC") TO P.
           DISPLAY "ZG1=" P.
           MOVE FUNCTION FIND-STRING(H ZG) TO P.
           DISPLAY "ZG2=" P.
      *> r5 over the other zero-length DATA ITEM shape (§2023:8.5.4 GR9: a reference-modified item
      *> resolved to length zero, permitted by the >>REF-MOD-ZERO-LENGTH directive above). If the
      *> slice were read as the whole item these would answer 1, so both discriminate.
           MOVE FUNCTION FIND-STRING(H(1:0) "A") TO P.
           DISPLAY "ZR1=" P.
           MOVE FUNCTION FIND-STRING(H H(1:0)) TO P.
           DISPLAY "ZR2=" P.
      *> r3, the degenerate no-match: argument-2 is 9 characters, argument-1 is 3, so no substring of
      *> argument-1 can equal argument-2 and no match is found.
           MOVE FUNCTION FIND-STRING(ND H) TO P.
           DISPLAY "NDLONG=" P.
           STOP RUN.
       END PROGRAM L1FSZERO.
