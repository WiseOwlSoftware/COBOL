*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb505-table-value-subscript-count
*> rules: [SR-13.18.63.3-20]
*> portable: unverified
*>---
      *> ISO 13.18.63.3 SR20: "In one FROM phrase, there shall be one subscript-1 specified for each
      *> OCCURS clause for the subject of the entry or superordinate to that entry, specified in the same
      *> order as a subscripted reference to the subject of the entry would be specified."
      *> C is two-dimensional - R's OCCURS and its own - so a one-subscript FROM phrase has no
      *> correspondence to check anything else against.  The rule had NO SITE (kb/Work PB505): a wrong
      *> count reached the landable-scope stage, COBOL0899, and was reported as a compiler limitation.
      *> SR20 carries no version proviso; at 85 COBOL0900 is reported alongside.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB505N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
           05 R OCCURS 2.
               10 C PIC X OCCURS 3 VALUE "A" FROM (1).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY C(1 1)
           STOP RUN.
*>--- test
*> id: pb505-table-value-subordinate-dynamic-no-to
*> rules: [SR-13.18.63.3-22]
*> portable: unverified
*>---
      *> ISO 13.18.63.3 SR22: "A VALUE clause without the TO phrase shall not be specified in the same
      *> entry as an OCCURS clause with a DYNAMIC phrase but no TO phrase, OR IN ANY ENTRY SUBORDINATE TO
      *> SUCH AN OCCURS CLAUSE."  X is subordinate to G, whose OCCURS DYNAMIC specifies no TO (expected)
      *> capacity, and X's VALUE has no TO phrase - so 13.18.63.4 GR14's implied subscript-2 has no
      *> number to take.  The SAME-ENTRY arm was implemented; this one had no site and its population
      *> exited through the landable-scope stage instead (kb/Work PB505).
      *> MEASURED AT ALL FOUR EDITIONS: COBOL1588 is reported at every one.  SR22 carries no version
      *> proviso, so it does not stop applying because OCCURS DYNAMIC is a COBOL-2014 construct - below
      *> 2014 the construct's own introduction gate (COBOL0900, and the format-2 VALUE's at 85) is
      *> reported ALONGSIDE the syntax rule, not instead of it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB505N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GG.
           05 G OCCURS DYNAMIC CAPACITY IN C1.
               10 X PIC X(2) VALUE "AB" FROM (1).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY X(1)
           STOP RUN.
*>--- test
*> id: pb1716-table-value-nested-dynamic-span
*> rules: [SR-13.18.63.3-23]
*> portable: unverified
*>---
      *> ISO 13.18.63.3 SR23: "If the TO phrase is specified and an OCCURS clause with a DYNAMIC phrase
      *> but no TO phrase is specified in the same entry or in any superordinate entry, the values of
      *> subscript-1 and subscript-2 corresponding to all levels higher than that of the OCCURS clause,
      *> if applicable, shall be equal".
      *> The rule binds EVERY such OCCURS clause.  Here both are unbounded: G's has no level above it,
      *> but T's has G's, and FROM (1 1) TO (2 1) differs there - 13.18.63.4 GR12's odometer would
      *> have to carry OUT of T's dimension, which has no ceiling.  kb/Work PB1716: the screen tested
      *> only the OUTERMOST unbounded dimension, so this program compiled clean after a 23-second fill
      *> that ran to a 64,000,000-element cap.  COBOL1946 is reported at every edition; below 2014
      *> the OCCURS DYNAMIC introduction gate is reported ALONGSIDE it, not instead of it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1716N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
           03 G OCCURS DYNAMIC CAPACITY IN C0.
               05 T PIC X OCCURS DYNAMIC CAPACITY IN C1
                   VALUE "A" FROM (1 1) TO (2 1).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY T(1 1)
           STOP RUN.
*>--- test
*> id: pb505-table-value-dynamic-span-levels
*> rules: [SR-13.18.63.3-23]
*> portable: unverified
*>---
      *> ISO 13.18.63.3 SR23: "If the TO phrase is specified and an OCCURS clause with a DYNAMIC phrase
      *> but no TO phrase is specified in the same entry or in any superordinate entry, the values of
      *> subscript-1 and subscript-2 corresponding to all levels higher than that of the OCCURS clause,
      *> if applicable, shall be equal".
      *> T's own OCCURS DYNAMIC specifies no TO capacity, so its dimension has no ceiling and
      *> 13.18.63.4 GR12's odometer can never carry OUT of it into G's - which is what FROM (1 1) TO
      *> (2 3) asks it to do.  The rule had NO reachable population before kb/Work PB505 landed: its
      *> antecedent needs more than one subscript position, and every such tuple was refused by the
      *> landable-scope stage (COBOL0899), so a green test pinned the STAGE and SR23 looked covered.
      *> MEASURED AT ALL FOUR EDITIONS: COBOL1946 is reported at every one.  SR23 carries no version
      *> proviso; below 2014 the OCCURS DYNAMIC introduction gate (COBOL0900, and the format-2
      *> VALUE's at 85) is reported ALONGSIDE it, not instead of it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB505N4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GG.
           05 G OCCURS 2.
               10 T PIC X OCCURS DYNAMIC CAPACITY IN C1
                   VALUE "A" FROM (1 1) TO (2 3).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY T(1 1)
           STOP RUN.
*>--- test
*> id: pb1716_table_value_element_count
*> rules: [SR-13.18.63.3-23, GR-13.18.63.4-12]
*> accept: [2014]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1716EC.
      *> kb/Work PB1716 - A FORMAT 2 (TABLE) VALUE FILLS EXACTLY THE ELEMENTS ITS PHRASE NAMES.
      *> The fill used to be bounded only by a 64,000,000-element cap, and a phrase that violated
      *> 13.18.63.3 SR23 ran all the way to it before being rejected.  The fill is now counted BEFORE
      *> it starts, as the mixed-radix distance from subscript-1 to subscript-2; every line below
      *> overlays a counted phrase on a whole-table "-" phrase, so one element too many or too few
      *> shows up as a wrong character next to a "-".
      *>
      *> EXPECTED VALUES ARE DERIVED FROM THE SPEC, and were written down before the confirming run:
      *>   13.18.63.4 GR12 - "Consecutive table elements are referenced by incrementing by 1 the
      *>     subscript that represents the least inclusive dimension of the table.  When any reference
      *>     to a subscript, prior to incrementing it, is equal to the maximum number of occurrences ...
      *>     that subscript is set to 1 and the subscript for the next most inclusive dimension of the
      *>     table is incremented by 1."
      *>   13.18.63.4 GR13 - under TO, "all occurrences of literal-1 are reused, in the order
      *>     specified, as a source during the initialization described in General rule 12".
      *>   13.18.63.4 GR15 - "If multiple specifications of the FROM phrase reference the same table
      *>     element, the value defined by the last specified FROM phrase in the VALUE clause is
      *>     assigned to the table element."
      *>   13.18.63.3 SR23 - with a TO phrase over an OCCURS DYNAMIC clause that has no TO phrase,
      *>     "the values of subscript-1 and subscript-2 corresponding to all levels higher than that
      *>     of the OCCURS clause, if applicable, shall be equal" - so a dimension with no ceiling may
      *>     be spanned only at the MOST inclusive level that differs.
      *>
      *> LINE 1  A CARRY BETWEEN THE TUPLES, 2x3 fixed.  "A" "B" "C" FROM (1 3) TO (2 1) names two
      *>         elements, (1 3) and (2 1): A, B.  C is never used.                     -> 1[--A|B--]
      *> LINE 2  AN UNBOUNDED OUTER DIMENSION.  U-TAB is OCCURS DYNAMIC with no TO; SR23 constrains
      *>         no level above it, so FROM (1 2) TO (2 2) spans it: (1 2)=1 (1 3)=2, carry out of
      *>         the bounded inner dimension, (2 1)=3 (2 2)=4.  "5" is never used.     -> 2[-12|34-]
      *> LINE 3  TWO NESTED UNBOUNDED DIMENSIONS.  SR23 holds for the inner one because level 1 is
      *>         equal (2 = 2); FROM (2 1) TO (2 3) names three elements: P, Q, P.     -> 3[PQP]
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B-REC.
           03 B-TAB OCCURS 2.
               05 B-X PIC X OCCURS 3
                   VALUES ARE "-" FROM (1 1) TO (2 3)
                              "A" "B" "C" FROM (1 3) TO (2 1).
       01 U-REC.
           03 U-TAB OCCURS DYNAMIC CAPACITY IN U-CAP.
               05 U-X PIC X OCCURS 3
                   VALUES ARE "-" FROM (1 1) TO (2 3)
                              "1" "2" "3" "4" "5" FROM (1 2) TO (2 2).
       01 N-REC.
           03 N-TAB OCCURS DYNAMIC CAPACITY IN N-CAP.
               05 N-X PIC X OCCURS DYNAMIC CAPACITY IN N-XCAP
                   VALUES ARE "P" "Q" FROM (2 1) TO (2 3).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "1[" B-X(1 1) B-X(1 2) B-X(1 3) "|"
                        B-X(2 1) B-X(2 2) B-X(2 3) "]"
           DISPLAY "2[" U-X(1 1) U-X(1 2) U-X(1 3) "|"
                        U-X(2 1) U-X(2 2) U-X(2 3) "]"
           DISPLAY "3[" N-X(2 1) N-X(2 2) N-X(2 3) "]"
           GOBACK.
END PROGRAM PB1716EC.
*>--- test
*> id: pb575-cond-name-bit-group-alnum-value
*> rules: [SR-13.18.63.3-24]
*> portable: unverified
*>---
*> ISO 13.18.63.3 SR24 -> SR10: a boolean subject's VALUE literals shall be boolean literals or ZERO; a plain
*> alphanumeric literal does not conform. 13.18.29.4 GR1 b) gives a GROUP-USAGE BIT group "class and category
*> boolean", so the CLASS half of SR10 binds a bit-group conditional variable exactly as it binds the elementary
*> twin (the SIZE half does not reach a condition-name subject at all -- 13.18.63.3 SR4/SR5/SR10 name "an
*> elementary item" and a "group item" as the VALUE-clause bearer, kb/Work PB598). The screen used to read the
*> raw PICTURE, which a group does not have, so this compiled AND RAN (kb/Work PB575 + PB728).
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB575A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 BG GROUP-USAGE BIT.
   88 C-ALNUM VALUE "AB".
   05 E1 PIC 1(4) USAGE BIT.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
*>--- test
*> id: pb575-cond-name-national-group-alnum-value
*> rules: [SR-13.18.63.3-24]
*> portable: unverified
*>---
*> ISO 13.18.63.3 SR5: a category-national subject's VALUE literals shall be national literals or figurative
*> constants; a plain alphanumeric literal does not conform. 13.18.29.4 GR2 b) gives a GROUP-USAGE NATIONAL
*> group "class and category national", so SR5's class rule binds a national-group conditional variable exactly
*> as it binds the elementary twin. The screen used to read the raw PICTURE, which a group does not have, so
*> this compiled AND RAN (kb/Work PB575 + PB728).
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB575B.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 NG GROUP-USAGE NATIONAL.
   88 N-ALNUM VALUE "AB".
   05 E2 PIC N(3).
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
*>--- test
*> id: pb551-condition-name-under-constant-record
*> rules: [SR-13.18.63.3-25]
*> portable: unverified
*>---
*> ISO 1989:2023 13.18.63.3 SR25 - "A format 3, 4, or 5 VALUE clause shall not be specified in any data
*> description entry that contains the CONSTANT RECORD clause, or in any data description entry subordinate
*> to a data description entry that contains the CONSTANT RECORD clause." CONSTANT RECORD is a COBOL-2014
*> introduction (below it the clause itself draws COBOL0900). MEASURED BEFORE: compiled clean and F was
*> live - the program displayed YES (kb/Work PB551). The record's FORMAT-1 VALUE on X stays legal; only the
*> level-88 is refused. (COBOL2406)
IDENTIFICATION DIVISION.
PROGRAM-ID. PB551CR88.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 CR CONSTANT RECORD.
    05 X PIC 9 VALUE 1.
    88 F VALUE 1.
PROCEDURE DIVISION.
MAIN.
    IF F DISPLAY "YES" ELSE DISPLAY "NO" END-IF
    STOP RUN.
*>--- test
*> id: pb551_constant_record_value_content
*> rules: [SR-13.18.63.3-25]
*> accept: [2014, 2023]
*> portable: unverified
*>---
      *> ISO/IEC 1989:2023 13.18.63.3 SR25 (kb/Work PB551) forbids a format 3, 4 or 5 VALUE clause in or under a
      *> CONSTANT RECORD entry - and ONLY those formats. The FORMAT-1 VALUEs of the record's own entries are its
      *> content (13.18.15.4), and a condition-name on an item OUTSIDE the constant record is untouched.
      *> WHY EACH LINE CAN FAIL:
      *>   CR=      the record's format-1 content, [7AB]; a screen barring every VALUE under the record refuses it.
      *>   FLAG=    Y - the level-88 on W (not in the constant record) still binds and evaluates.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB551CRPOS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CR CONSTANT RECORD.
           05 X PIC 9 VALUE 7.
           05 Y PIC X(2) VALUE "AB".
       01 W PIC 9 VALUE 7.
           88 W-SEVEN VALUE 7.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "CR=[" X Y "]"
           IF W-SEVEN DISPLAY "FLAG=Y" ELSE DISPLAY "FLAG=N" END-IF
           GOBACK.
END PROGRAM PB551CRPOS.
*>--- test
*> id: pb552-value-through-not-ascending
*> rules: [SR-13.18.63.3-26]
*> portable: unverified
*>---
      *> ISO §2023:13.18.63.3 SR26 - every THROUGH pair of a condition-name's VALUE clause ascends.
      *> "When the THROUGH phrase is specified: a) when literal-2 is of a class other than alphanumeric
      *> or national, the value of literal-2 shall be less than the value of literal-3. b) when literal-2
      *> is of class alphanumeric or national, and the runtime collating sequence is known, the value of
      *> literal-2 shall be less than the value of literal-3."
      *> cite.py --check 13.18.63.3 "the value of literal-2 shall be less than the value of literal-3"
      *>   -> OK §2023:13.18.63.3 SR26
      *> "known" (b): every sequence this processor fixes at compile time - an alphabet named by IN, the
      *> PROGRAM COLLATING SEQUENCE, the native order - is known; only a LOCALE one is not (SR26 NOTE;
      *> docs/CONFORMANCE.md D-RANGE-KNOWN, kb/Work PB552). Each 88 below is one arm, each refused with
      *> COBOL2961; the .err pins the first. Before PB552 all compiled clean and each condition was
      *> simply never TRUE.
      *>   C-NUM   5 THRU 1          a) reversed numeric
      *>   C-EQ    5 THRU 5          a) "less than": an equal pair is refused too
      *>   C-LIST  1 THRU 3, 9 THRU 7    the SECOND pair of a list
      *>   C-DEC   9.5 THRU 1.5      a) non-integer
      *>   C-PCS   "A" THRU "M"      b) inverted under the PROGRAM COLLATING SEQUENCE AL (A=25, M=13)
      *>   C-IN    "D" THRU "P" IN AL    b) inverted in the NAMED alphabet (D=22, P=10), ascending natively
      *> The conforming twins compile: 1 THRU 5, "M" THRU "A" IN AL (pinned by 2002/pb398_range_in_alphabet,
      *> 2002/pb502_value_range_in_alphabet). The IN phrase is COBOL 2002; the rule is edition-invariant.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB552NEG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. XCOMP PROGRAM COLLATING SEQUENCE IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS "ZYXWVUTSRQPONMLKJIHGFEDCBA".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CV PIC 9.
          88 C-NUM  VALUE 5 THRU 1.
          88 C-EQ   VALUE 5 THRU 5.
          88 C-LIST VALUE 1 THRU 3, 9 THRU 7.
       01 CK PIC 9V9.
          88 C-DEC  VALUE 9.5 THRU 1.5.
       01 CX PIC X.
          88 C-PCS  VALUE "A" THRU "M".
          88 C-IN   VALUE "D" THRU "P" IN AL.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
*>--- test
*> id: ec_range_invalid
*> rules: [SR-13.18.63.3-26, GR-14.7.8-1, GR-14.7.8-2, GR-14.9.13.4-2, GR-14.9.13.4-4, RV-15.33.3-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> EC-RANGE-INVALID (ISO §2023:14.7.8 GR2 (THROUGH phrase), spec :24863; Table 13 Nonfatal): an alphanumeric or
      *> national THRU range whose starting value collates AFTER its ending value (an inverted range) — in a level-88
      *> VALUE clause or an EVALUATE WHEN range — sets the nonfatal EC-RANGE-INVALID and the range is treated as EMPTY.
      *> A numeric descending range (rule 1) sets NO exception. Observed via FUNCTION EXCEPTION-STATUS under
      *> >>TURN EC-RANGE-INVALID CHECKING ON.
      *> A level-88 range reaches the run-time arm only when its collating sequence is UNKNOWN at compile time:
      *> §2023:13.18.63.3 SR26 requires literal-2 less than literal-3 for a numeric range, and for a character range
      *> "when ... the runtime collating sequence is known" (cite.py OK; COBOL2961, kb/Work PB552), and "The
      *> runtime collating sequence is unknown when the collating sequence is defined by a locale". So the
      *> inverted 88 is ordered IN a LOCALE alphabet, and the numeric descending range is an EVALUATE WHEN range,
      *> which no syntax rule orders.
      >>TURN EC-RANGE-INVALID CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EC-RNG-IV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET LOC IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-C PIC X VALUE "M".
          88 VALID-RANGE VALUE "A" THRU "Z".
          88 INV-RANGE   VALUE "Z" THRU "A" IN LOC.
       01 WS-N PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
      *> valid alphanumeric range (M in A..Z): membership true, no EC.
           IF VALID-RANGE DISPLAY "VALID-TRUE" ELSE DISPLAY "VALID-FALSE" END-IF.
           DISPLAY "V[" FUNCTION EXCEPTION-STATUS "]".
      *> numeric inverted range (9 THRU 1): rule 1 sets no EC; the WHEN is not taken.
           EVALUATE WS-N
               WHEN 9 THRU 1 DISPLAY "NUM-TRUE"
               WHEN OTHER    DISPLAY "NUM-FALSE"
           END-EVALUATE.
           DISPLAY "N[" FUNCTION EXCEPTION-STATUS "]".
      *> level-88 inverted alphanumeric range (Z THRU A in the locale): EC-RANGE-INVALID, membership false (empty).
           IF INV-RANGE DISPLAY "INV-TRUE" ELSE DISPLAY "INV-FALSE" END-IF.
           DISPLAY "I88[" FUNCTION EXCEPTION-STATUS "]".
      *> EVALUATE WHEN inverted alphanumeric range: EC set, WHEN not taken (empty range).
           EVALUATE WS-C
               WHEN "Z" THRU "A" DISPLAY "EVAL-MATCH"
               WHEN OTHER        DISPLAY "EVAL-OTHER"
           END-EVALUATE.
           DISPLAY "IEV[" FUNCTION EXCEPTION-STATUS "]".
           GOBACK.
END PROGRAM EC-RNG-IV.
*>--- test
*> id: pb502_value_range_in_alphabet
*> rules: [SR-13.18.63.3-26, SR-13.18.63.3-31, GR-13.18.63.4-18, FMT-13.18.63.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 13.18.63.2 format 3's trailing `[ IN alphabet-name-1 ]` over a level-88 condition-name VALUE
      *> range. 13.18.63.4 GR18 defers the whole question: "The manner of determining the range of values
      *> specified by the THROUGH phrase is described in 14.7.8, THROUGH phrase." 14.7.8 GR2: with no
      *> phrase "the collating sequence is defined by the implementor" (this compiler's default is the
      *> PROGRAM COLLATING SEQUENCE); "when the IN alphabet-name phrase is specified, the collating sequence
      *> used for range evaluation is the collating sequence defined by that alphabet"; "the range of values
      *> includes all values collating at the starting value and all successive ascending values in the
      *> applicable collating sequence up to and including all values collating at the ending value"; and
      *> "when the value of literal-1 is greater than the value of literal-2 in the collating sequence in
      *> effect at runtime, the EC-RANGE-INVALID exception condition is set to exist, and, upon completion of
      *> any exception processing, execution proceeds as if the range of values were empty."
      *>
      *> ⛔ NO PROGRAM COLLATING SEQUENCE IS DECLARED, AND THAT IS THE POINT. kb/Work PB502's arm of the
      *> phrase (the VALUE clause; the EVALUATE twin is PB398) was PARSED AND DROPPED, a silent wrong answer,
      *> and the sibling golden 2002/pb398_range_in_alphabet cannot catch its return: that program names the
      *> SAME alphabet in PROGRAM COLLATING SEQUENCE, so its level-88 legs answer identically whether the IN
      *> phrase is read or discarded. Here rule 2's no-phrase arm resolves to the NATIVE sequence and every
      *> IN leg below is the OPPOSITE of its no-phrase twin, so dropping the phrase again flips a line.
      *>
      *> POSITIONS. `ALPHABET ALPHA-REV IS "Z" THRU "A"` - 12.3.7.4 GR7 k) 5.: "if the THROUGH phrase is
      *> specified, the set of consecutive characters in the native character set beginning with the
      *> character specified by the value of literal-1, and ending with the character specified by the value
      *> of literal-2, is assigned a successive ascending position in the collating sequence being
      *> specified", and that set "may specify characters of the native character set in either ascending or
      *> descending sequence"; GR7 k) 2. is the same ascending-order rule for a literal list. So Z=1, Y=2 ...
      *> A=26, giving Q=10, P=11, O=12, M=14, D=23. GR7 k) 3. places every unlisted character above them.
      *> WS-A holds "M" - position 14 under ALPHA-REV, x4D natively.
      *>
      *>   A  `VALUE "P" THRU "D" IN ALPHA-REV`        -> 11 <= 14 <= 23, ascending under ALPHA-REV and M is
      *>      inside                                                                    -> TRUE   -> A=T
      *>      (NATIVE would give "P" x50 > "D" x44, an inverted and therefore EMPTY range -> A=F.)
      *>   C  `VALUE "D" THRU "P"`, NO phrase -> rule 2's implementor arm, i.e. the PROGRAM COLLATING
      *>      SEQUENCE, which is the native one here: x44 <= x4D <= x50                  -> TRUE   -> C=T
      *>      (This is the control: it proves A and B are the PHRASE and not a global change of sequence.)
      *>   D  `VALUE "Q" THRU "O", "P" THRU "D" IN ALPHA-REV` - the bracket stands OUTSIDE the repeated
      *>      literal group in the printed format, so ONE alphabet governs EVERY range in the set. Under
      *>      ALPHA-REV the first range is 10..12 (14 is outside -> false) and the second is 11..23
      *>      (14 inside -> true); the disjunction of 13.18.63.4 GR18's value set  -> TRUE   -> D=T
      *>      (NATIVE would make BOTH ranges inverted and empty                            -> D=F.)
      *>   E  `VALUE "P" THRU "D" IN ALPHA-REV WHEN SET TO FALSE IS "Q"` - the PRINTED bracket ORDER. Format
      *>      3 puts `[ IN alphabet-name-1 ]` at the end of the repeated-group line and
      *>      `[ WHEN SET TO FALSE IS literal-4 ]` on the LINE AFTER it, so IN comes FIRST, and 5.2.6.2
      *>      makes that order part of the format. Same range as A, and literal-4 does not disturb it
      *>                                                                                -> TRUE   -> E=T
      *>   B  `VALUE "D" THRU "P" IN ALPHA-REV` - 23 > 11: literal-1 collates AFTER literal-2 under
      *>      ALPHA-REV. That leg moved to conformance:cases/13.18.63-VALUE/pb552-value-through-not-ascending: ALPHA-REV
      *>      is a sequence the compiler KNOWS, so 13.18.63.3 SR26 b) refuses the inverted range at compile
      *>      time (COBOL2961, kb/Work PB552) - in the NAMED sequence, which is what B pinned here (NATIVE
      *>      would give x44 <= x4D <= x50, a perfectly ordered range). A and E are its mirror: inverted
      *>      NATIVELY, they compile only because the phrase is read.
      *>
      *> EXC-STATUS is taken after A, C, D and E - every one of which is ascending in the sequence rule 2
      *> puts it under - so no EC-RANGE-INVALID exists and FUNCTION EXCEPTION-STATUS returns spaces; a
      *> compiler that weighed the ranges natively would raise it for A, D and E.
       >>TURN EC-RANGE-INVALID CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB502VALRNGALPH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALPHA-REV IS "Z" THRU "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X VALUE "M".
           88 A-ASC   VALUE "P" THRU "D" IN ALPHA-REV.
           88 A-NONE  VALUE "D" THRU "P".
           88 A-MULTI VALUE "Q" THRU "O", "P" THRU "D" IN ALPHA-REV.
           88 A-ORDER VALUE "P" THRU "D" IN ALPHA-REV WHEN SET TO FALSE IS "Q".
       PROCEDURE DIVISION.
       MAIN-P.
           IF A-ASC   DISPLAY "A=T" ELSE DISPLAY "A=F" END-IF
           IF A-NONE  DISPLAY "C=T" ELSE DISPLAY "C=F" END-IF
           IF A-MULTI DISPLAY "D=T" ELSE DISPLAY "D=F" END-IF
           IF A-ORDER DISPLAY "E=T" ELSE DISPLAY "E=F" END-IF
           DISPLAY "EXC-STATUS=" FUNCTION EXCEPTION-STATUS
           GOBACK.
END PROGRAM PB502VALRNGALPH.
