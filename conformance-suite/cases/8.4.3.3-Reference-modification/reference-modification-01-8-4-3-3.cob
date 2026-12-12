      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb297_figurative_refmod_relation
      *> rules: [GR-8.4.3.3.4-4, GR-8.4.3.3.4-5, GR-8.8.4.2.7-1, GR-8.8.4.2.7-2, 1985-GR-IV.4.3.8.4.4-1, 1985-GR-VI.6.3.1.1.2-L2.1, 1985-GR-VI.6.3.1.1.2-L2.2]
      *> accept: [85]
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB297G1.
      *> ISO 8.3.3.6.4 GR2 - "When a figurative constant represents a
      *> string of one or more characters and the length of the string
      *> is specified in the rules for the context in which the
      *> figurative constant is used, then when this figurative
      *> constant is specified in a VALUE clause or in association with
      *> a fixed-length data item, literal, or intermediate result, the
      *> string of characters is repeated character by character until
      *> the size of the resultant string is greater than or equal to
      *> the number of character positions in the associated data item,
      *> literal, or intermediate result.  This resultant string is
      *> then truncated from the right until the number of character
      *> positions remaining is equal either to 1 or to the number of
      *> character positions in the associated data item, literal, or
      *> intermediate result, whichever is greater."
      *> ISO 8.3.3.6.4 GR2 NOTE 1 - "A figurative constant is
      *> associated with a data item or literal when, for example, the
      *> figurative constant is moved to it, COMPARED WITH IT, or
      *> paired with it in a binary operation."
      *>
      *> WHICH OPERAND IS THE ASSOCIATED ONE (kb/Work PB297).  For a
      *> reference-modified operand it is THE SLICE, not the item the
      *> slice was carved from: 8.4.3.3.4 GR5 - "Reference modification
      *> creates a unique data item that is a subset of the data item
      *> referenced by identifier-1" - and GR5 c) - "The evaluation of
      *> length specifies the number of bit positions or character
      *> positions of the data item to be used in the operation."  The
      *> compiler used to size the figurative from the BASE item's
      *> PICTURE, so every T01..T09 line below answered the opposite of
      *> what these rules require.  8.8.4.2.7 rule 2 then hid it for
      *> SPACE alone: "comparison proceeds as though the shorter
      *> operand were extended on the right by sufficient alphanumeric
      *> spaces" - the pad and the figurative coincide, so T10 was
      *> right by accident while T01 was wrong.  T10 is kept as the
      *> no-regression guard for exactly that reason.
      *>
      *> Every expected value below is DERIVED, not measured.  LOW-VALUE
      *> is the lowest and HIGH-VALUE the highest ordinal position in
      *> the native runtime collating sequence (8.3.3.6.4 GR6/GR7); no
      *> PROGRAM COLLATING SEQUENCE clause is present, so the native
      *> sequence is in effect and 8.8.4.2.7's standard comparison
      *> applies.
      *>  T01 X(1:1) is one position holding LOW-VALUE; GR2 sizes the
      *>      figurative to ONE position -> equal-length, equal -> Y.
      *>  T02 widths already coincide (2 and 2) -> Y (the control that
      *>      passed even with the defect).
      *>  T03 the unmodified item, 4 and 4 -> Y (second control).
      *>  T04 a non-1 leftmost-position, one position -> Y.
      *>  T05 leftmost-position and length are DATA ITEMS (I=2, L=2),
      *>      so no compile-time width for the slice exists at all;
      *>      positions 2..3 are LOW-VALUE -> Y.
      *>  T06 length omitted: GR5 c) - "the unique data item extends
      *>      from and includes the position identified by
      *>      leftmost-position up to and including the rightmost
      *>      position" -> positions 3..4, two LOW-VALUEs -> Y.
      *>  T07 the HIGH-VALUE twin of T01 -> Y.
      *>  T08 ORDERING, not equality: the two operands are equal at
      *>      length 1, so LESS is false -> N.
      *>  T09 HIGH-VALUE slice against LOW-VALUE at length 1: the
      *>      highest ordinal position is greater than the lowest -> Y.
      *>  T10 the SPACE case the defect could not reach -> Y.
      *>  T11 LOW-VALUE slice against SPACE: lowest ordinal position vs
      *>      space, unequal -> N.
      *>  T12 ALL "ab" sized to 2 -> "ab"; A(1:2) is "ab" -> Y.
      *>  T13 ALL "ab" sized to 3: repeated to "abab" (>= 3), then
      *>      truncated from the right to 3 -> "aba"; A(1:3) is
      *>      "aba" -> Y.
      *>  T14 ALL "ab" sized to 1 -> "a"; A(1:1) is "a" -> Y.
      *>  T15 A(2:2) is "ba" against ALL "ab" sized to 2 = "ab";
      *>      position 1 differs -> N.
      *>  T16 TWO figuratives: no associated data item exists, so GR2
      *>      does not apply and 8.3.3.6.4 GR3 c) gives each "the
      *>      length of literal-1" -> "ab" and "aba"; 8.8.4.2.7 rule 2
      *>      extends the shorter with a space -> "ab " vs "aba",
      *>      differing at position 3 -> N.  (8.8.4.2.3 SR3 admits two
      *>      literal operands: "All literals shall be of class
      *>      alphanumeric, national, or numeric".)
      *>  T17 GR3 b) - "When a figurative constant is other than ALL
      *>      literal-1, the length of the string is one character" ->
      *>      one LOW-VALUE against one LOW-VALUE -> Y.
      *>  T18 GR3 b) gives SPACE one position, GR3 c) gives ALL "  "
      *>      two; rule 2 space-extends the shorter -> Y.
      *>  T19 the figurative on the LEFT of the relation -> Y.
      *>  T20 the figurative on the left, ORDERING, against a slice:
      *>      HIGH-VALUE sized to 2 exceeds two LOW-VALUEs -> Y.
      *>  T21 the negated relation over the same pair as T01 -> N.
      *>  T22 a table element's slice -> Y.
      *>  T23 EVALUATE lowers to the same relation -> Y.
      *>  T24 a reference-modified GROUP (8.4.3.3.3 SR1 admits "an
      *>      alphanumeric group item"): G(1:2) is two LOW-VALUEs -> Y.
      *>  T25 G(3:2) is two spaces -> Y.
      *>  T26 the UNMODIFIED group still sizes to the group's own four
      *>      positions: "<LOW><LOW>  " is not four LOW-VALUEs -> N.
      *>
      *> Reference modification, figurative constants and ALL literal-1
      *> are all COBOL-85 constructs and no Annex E change touches
      *> these rules, so this program is 85 source; the edition axis is
      *> pinned by FigurativeSizingTests.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X  PIC X(4) VALUE LOW-VALUES.
       01 H  PIC X(4) VALUE HIGH-VALUES.
       01 A  PIC X(4) VALUE "abab".
       01 S  PIC X(4) VALUE SPACES.
       01 G.
          05 G1 PIC X(2) VALUE LOW-VALUES.
          05 G2 PIC X(2) VALUE SPACES.
       01 T.
          05 TE PIC X(4) OCCURS 3 TIMES.
       01 I  PIC 9 VALUE 2.
       01 L  PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN.
           MOVE LOW-VALUES TO TE(2)
           IF X(1:1) = LOW-VALUE
              DISPLAY "T01=Y" ELSE DISPLAY "T01=N" END-IF
           IF X(1:2) = LOW-VALUES
              DISPLAY "T02=Y" ELSE DISPLAY "T02=N" END-IF
           IF X = LOW-VALUES
              DISPLAY "T03=Y" ELSE DISPLAY "T03=N" END-IF
           IF X(2:1) = LOW-VALUE
              DISPLAY "T04=Y" ELSE DISPLAY "T04=N" END-IF
           IF X(I:L) = LOW-VALUES
              DISPLAY "T05=Y" ELSE DISPLAY "T05=N" END-IF
           IF X(3:) = LOW-VALUES
              DISPLAY "T06=Y" ELSE DISPLAY "T06=N" END-IF
           IF H(1:1) = HIGH-VALUE
              DISPLAY "T07=Y" ELSE DISPLAY "T07=N" END-IF
           IF H(1:1) < HIGH-VALUE
              DISPLAY "T08=Y" ELSE DISPLAY "T08=N" END-IF
           IF H(1:1) > LOW-VALUE
              DISPLAY "T09=Y" ELSE DISPLAY "T09=N" END-IF
           IF S(1:1) = SPACE
              DISPLAY "T10=Y" ELSE DISPLAY "T10=N" END-IF
           IF X(1:1) = SPACE
              DISPLAY "T11=Y" ELSE DISPLAY "T11=N" END-IF
           IF A(1:2) = ALL "ab"
              DISPLAY "T12=Y" ELSE DISPLAY "T12=N" END-IF
           IF A(1:3) = ALL "ab"
              DISPLAY "T13=Y" ELSE DISPLAY "T13=N" END-IF
           IF A(1:1) = ALL "ab"
              DISPLAY "T14=Y" ELSE DISPLAY "T14=N" END-IF
           IF A(2:2) = ALL "ab"
              DISPLAY "T15=Y" ELSE DISPLAY "T15=N" END-IF
           IF ALL "ab" = ALL "aba"
              DISPLAY "T16=Y" ELSE DISPLAY "T16=N" END-IF
           IF LOW-VALUE = LOW-VALUE
              DISPLAY "T17=Y" ELSE DISPLAY "T17=N" END-IF
           IF SPACE = ALL "  "
              DISPLAY "T18=Y" ELSE DISPLAY "T18=N" END-IF
           IF LOW-VALUE = X(1:1)
              DISPLAY "T19=Y" ELSE DISPLAY "T19=N" END-IF
           IF HIGH-VALUE > X(1:2)
              DISPLAY "T20=Y" ELSE DISPLAY "T20=N" END-IF
           IF X(1:1) NOT = LOW-VALUE
              DISPLAY "T21=Y" ELSE DISPLAY "T21=N" END-IF
           IF TE(2)(1:1) = LOW-VALUE
              DISPLAY "T22=Y" ELSE DISPLAY "T22=N" END-IF
           EVALUATE X(1:1)
             WHEN LOW-VALUE DISPLAY "T23=Y"
             WHEN OTHER     DISPLAY "T23=N"
           END-EVALUATE
           IF G(1:2) = LOW-VALUES
              DISPLAY "T24=Y" ELSE DISPLAY "T24=N" END-IF
           IF G(3:2) = SPACES
              DISPLAY "T25=Y" ELSE DISPLAY "T25=N" END-IF
           IF G = LOW-VALUES
              DISPLAY "T26=Y" ELSE DISPLAY "T26=N" END-IF
           EXIT PROGRAM.
       END PROGRAM PB297G1.
      *>--- test
      *> id: pb1380_renames_ref_mod
      *> rules: [GR-8.4.3.3.4-5]
      *> accept: [85]
      *>---
      *> kb/Work PB1380 - a REFERENCE-MODIFIED level-66 RENAMES entry is
      *> the SLICE, never the whole alias. ISO 8.4.3.3.4 GR5: "Reference
      *> modification creates a unique data item that is a subset of the
      *> data item referenced by identifier-1"; 8.4.3.3.3 SR1 admits "an
      *> alphanumeric group item", which 13.18.45.4 GR2 says a THROUGH
      *> alias is; 13.18.45.4 GR1 gives a no-THROUGH alias "all of the
      *> data attributes of data-name-2" and its storage. Before the fix
      *> the resolver built the alias's place and returned BEFORE the
      *> reference modifier was applied, so every leg below bound the
      *> WHOLE alias: A1 moved all six characters, B1 overwrote the span.
      *> G = "ABC" + 123 + ("PQ" "RS") = ABC123PQRS (10 positions).
      *> A1 RN(2:3)    positions 2-4 of ABC123         -> BC1
      *> A2 RN(4:)     4 to the end of ABC123 (GR5c)   -> 123
      *> A3 RALL(3:5)  positions 3-7 of ABC123PQRS     -> C123P
      *> A4 RD2(2:2)   no-THROUGH alias of G2 (GR1)    -> 23
      *> A5 RG(2:2)    no-THROUGH alias of group G3    -> QR
      *> A6 RN(1:3) = "ABC" (a condition operand)     -> EQ
      *> B1 "XY" INTO RN(2:2)      only positions 2-3 -> AXY123PQRS
      *> B2 "9" INTO RD2(1:1)      numeric alias      -> G2 = 923
      *> B3 "8-*=" INTO RALL(6:4)  crosses G2, G31, G32 -> AXY928-*=S
      *> B4 "Z" INTO RG(2:1)       group alias        -> G3 = -Z=S
      *> B5 SPACES INTO RALL(9:)   figurative fill, positions 9-10
      *>                                              -> AXY928-Z
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1380-RENAMES-RM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 G1 PIC X(3) VALUE "ABC".
          05 G2 PIC 9(3) VALUE 123.
          05 G3.
             10 G31 PIC X(2) VALUE "PQ".
             10 G32 PIC X(2) VALUE "RS".
       66 RN RENAMES G1 THRU G2.
       66 RD2 RENAMES G2.
       66 RG RENAMES G3.
       66 RALL RENAMES G1 THRU G3.
       01 T PIC X(8).
       01  G2-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE RN (2:3) TO T.
           DISPLAY "A1=[" T "]".
           MOVE RN (4:) TO T.
           DISPLAY "A2=[" T "]".
           MOVE RALL (3:5) TO T.
           DISPLAY "A3=[" T "]".
           MOVE RD2 (2:2) TO T.
           DISPLAY "A4=[" T "]".
           MOVE RG (2:2) TO T.
           DISPLAY "A5=[" T "]".
           IF RN (1:3) = "ABC"
               DISPLAY "A6=EQ"
           ELSE
               DISPLAY "A6=NE".
           MOVE "XY" TO RN (2:2).
           DISPLAY "B1=[" G "]".
           MOVE "9" TO RD2 (1:1).
           MOVE G2 TO G2-E
           DISPLAY "B2=[" G2-E "]".
           MOVE "8-*=" TO RALL (6:4).
           DISPLAY "B3=[" G "]".
           MOVE "Z" TO RG (2:1).
           DISPLAY "B4=[" G3 "]".
           MOVE SPACES TO RALL (9:).
           DISPLAY "B5=[" G "]".
           EXIT PROGRAM.
       END PROGRAM PB1380-RENAMES-RM.
      *>--- test
      *> id: pb3960-refmod-all-zero-start
      *> rules: [GR-8.4.3.3.4-5]
      *> portable: unverified
      *>---
      *> kb/Work PB3960. At 85 the word ALL before the figurative ZERO is
      *> redundant (8.3.3.6.3 SR1 a), VCR Table 7 row 7.28), so ALL ZERO
      *> is the integer 0 and T(ALL ZERO:2) starts at position 0, refused
      *> COBOL2670 by 8.4.3.3.4 5) b) exactly as T(ZERO:2) is
      *> (pb3960-refmod-zero-start). From 2002 the program is refused
      *> earlier, for the ALL (COBOL0902, pb3846-all-zero-in-expression),
      *> so this witness is refused at 85 only for the range.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3960N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T    PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY T(ALL ZERO:2)
           STOP RUN.
      *>--- test
      *> id: pb3960-refmod-zero-length
      *> rules: [GR-8.4.3.3.4-5]
      *> portable: unverified
      *>---
      *> kb/Work PB3960. ISO 8.4.3.3.4 5) c): a specified length is a
      *> positive nonzero integer (zero only under REF-MOD-ZERO-LENGTH,
      *> 7.3.23; cite.py --check OK). The figurative ZEROS is the integer 0
      *> (8.8.1.1; 8.3.3.6.4 GR4), so T(2:ZEROS) is the zero length that
      *> T(2:0) is, refused COBOL2670 at compile time (owner decision R60).
      *> Before the fix the screen never saw the ZEROS and the program
      *> compiled and aborted at run time.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3960N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T    PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY T(2:ZEROS)
           STOP RUN.
      *>--- test
      *> id: pb3960-refmod-zero-start
      *> rules: [GR-8.4.3.3.4-5]
      *> portable: unverified
      *>---
      *> kb/Work PB3960. ISO 8.4.3.3.4 5) b): leftmost-position is a
      *> position of the item, 1 through its size (cite.py --check OK).
      *> The figurative ZERO is the integer 0 (8.8.1.1; 8.3.3.6.4 GR4),
      *> so T(ZERO:2) over PIC X(4) starts at position 0 exactly as T(0:2)
      *> does: the fatal EC-BOUND-REF-MOD, which this compiler refuses at
      *> compile time as COBOL2670 when the positions are literals (owner
      *> decision R60, 14.6.13.1.3 8) last paragraph). Before the fix the
      *> ZERO was bound as a computed temporary, the screen never saw it,
      *> and the program compiled and aborted at run time.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3960N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T    PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY T(ZERO:2)
           STOP RUN.
      *>--- test
      *> id: pb6351-intrinsic-result-ref-mod-length-past
      *> rules: [GR-8.4.3.3.4-5]
      *> portable: unverified
      *>---
      *> kb/Work PB6351. ISO 8.4.3.3.4 GR5c: "The sum of
      *> leftmost-position and length minus the value one shall be less
      *> than or equal to the number of positions in the data item
      *> referenced by identifier-1" (cite.py OK; 2002 and 2014 8.4.2.3.3
      *> GR5c, 1985 IV.4.3.8.4.4 GR4b). FUNCTION CURRENT-DATE returns 21
      *> character positions (15.21.1), so (1:22) runs past them and is
      *> refused while checking is off (COBOL2670).
      *> WHY THE LEG FAILS. A reference modifier applied to an intrinsic
      *> function result without the literal range screen accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6351LP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC X(22).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION CURRENT-DATE (1:22) TO B.
           STOP RUN.
      *>--- test
      *> id: pb6351-intrinsic-result-ref-mod-start-past
      *> rules: [GR-8.4.3.3.4-5]
      *> portable: unverified
      *>---
      *> kb/Work PB6351. ISO 8.4.3.3.4 GR5b: "Evaluation of
      *> leftmost-position shall result in a positive nonzero integer
      *> less than or equal to the number of positions in the data item
      *> referenced by identifier-1" (cite.py OK; 2002 and 2014 8.4.2.3.3
      *> GR5b, 1985 IV.4.3.8.4.4 GR4a). FUNCTION UPPER-CASE returns a
      *> value as long as argument-1 (15.97.1), here PIC X(10), so (20:5)
      *> starts past it; with checking off the statement is the fatal
      *> EC-BOUND-REF-MOD the compiler detects, refused (COBOL2670) as
      *> A (20:5) over the PIC X(10) item is.
      *> WHY THE LEG FAILS. A reference modifier applied to an intrinsic
      *> function result without the literal range screen accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6351SP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(10) VALUE "abcdefghij".
       01 B PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION UPPER-CASE (A) (20:5) TO B.
           STOP RUN.
      *>--- test
      *> id: pb6351_intrinsic_result_ref_mod_bounds
      *> rules: [GR-8.4.3.3.4-5]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB6351. ISO 8.4.3.3.4 GR5b and GR5c (cite.py OK): a
      *> reference modifier of an intrinsic function result whose last
      *> position is the result's last position is within the item, so
      *> the literal range screen admits it. UPPER-CASE and REVERSE
      *> return as many positions as argument-1 (15.97.1, 15.78.1),
      *> PIC X(10) here; CURRENT-DATE returns 21 (15.21.1).
      *> UPPER-CASE (A) (6:5) is positions 6-10 of "ABCDEFGHIJ": FGHIJ.
      *> REVERSE (A) (10:1) is the last position of "jihgfedcba": a.
      *> CURRENT-DATE (21:1) is its last position; its length is 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6351BD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(10) VALUE "abcdefghij".
       01 B PIC X(5).
       01 C PIC X(1).
       01 N PIC 99.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION UPPER-CASE (A) (6:5) TO B.
           DISPLAY B.
           MOVE FUNCTION REVERSE (A) (10:1) TO C.
           DISPLAY C.
           COMPUTE N = FUNCTION LENGTH (FUNCTION CURRENT-DATE (21:1)).
           MOVE N TO N-E
           DISPLAY N-E.
           EXIT PROGRAM.
       END PROGRAM PB6351BD.
      *>--- test
      *> id: pb3960_figurative_zero_refmod_position
      *> rules: [GR-8.4.3.3.4-5, SR-8.4.3.3.3-4]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> THE FIGURATIVE ZERO IN A REFERENCE-MODIFICATION POSITION IS THE
      *> INTEGER 0 (kb/Work PB3960). ISO 8.4.3.3.3 SR4 makes the
      *> leftmost-position and the length arithmetic expressions, 8.8.1.1
      *> admits "the figurative constant ZERO (ZEROS, ZEROES)" in one, and
      *> 8.3.3.6.4 GR4 gives the zero format "the numeric value '0'" in a
      *> numeric context (each cite.py --check OK). Every legal position
      *> below is therefore an ordinary integer expression over ABCD, and
      *> each leg fails if the ZERO is read as anything but 0 or if the
      *> position the direct reader now gives it is lost:
      *>   T(ZERO + 2:2)         -> BC   (start 0 + 2 = 2, length 2)
      *>   T(2:ZERO + 2)         -> BC   (length 0 + 2 = 2)
      *>   T(ZERO + N:ZERO + 1)  -> B    (N = 2: a data-name beside ZERO)
      *>   T(4 - ZERO:1)         -> D    (start 4 - 0)
      *>   T(1:4 * ZERO + 3)     -> ABC  (4 * 0 + 3 = 3)
      *> The bare T(ZERO:2) and T(2:ZERO) are the value 0 as start and as
      *> length: 8.4.3.3.4 5) b) and c) refuse them (pb3960-refmod-zero-start,
      *> pb3960-refmod-zero-length), as T(0:2) is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3960A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T    PIC X(4) VALUE "ABCD".
       01 N    PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY T(ZERO + 2:2)
           DISPLAY T(2:ZERO + 2)
           DISPLAY T(ZERO + N:ZERO + 1)
           DISPLAY T(4 - ZERO:1)
           DISPLAY T(1:4 * ZERO + 3)
           EXIT PROGRAM.
       END PROGRAM PB3960A.
      *>--- test
      *> id: pb5780_refmod_numeric_compares_as_characters
      *> rules: [GR-8.4.3.3.4-6, GR-8.4.3.3.4-2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5780 - the 2023 twin: §2023:8.4.3.3.4 GR6a (the
      *> unique data item "is considered class and category
      *> alphanumeric"). The 1985 text, which the rest quotes:
      *> a reference-modified numeric item is class
      *> and category alphanumeric. §1985:IV.4.3.8.4.4 GR5: "the
      *> categories numeric, numeric edited, and alphanumeric edited
      *> are considered class and category alphanumeric"; GR2: the
      *> evaluation is "as if it were redefined" as an alphanumeric
      *> item. A relation with a numeric operand is then the
      *> nonnumeric comparison (§1985:VI.6.3.1.1.2: "For nonnumeric
      *> operands, or one numeric and one nonnumeric operand, a
      *> comparison is made with respect to a specified collating
      *> sequence of characters"): the integer is compared as its
      *> characters, the shorter operand padded with spaces.
      *> Why each leg can fail (the defect compared the inner item's
      *> numeric value):
      *>   RM=5    "005" with "5  " - unequal: NO (was YES).
      *>   RM2=5   "05" with "5 " - unequal: NO (was YES).
      *>   RM>5    "123" with "5  " - "1" precedes "5": NO (was YES).
      *>   RM=X3   "005" with "5  " (an X(3) item): NO.
      *>   RM=ZERO "005" with "000": NO.
      *>   RM=LIT  "005" with "005": YES.
      *>   RM=N3   "005" with N3 as characters "005": YES.
      *>   EVALUATE N3 (1:3) WHEN 5: "005" with "5": the OTHER arm.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5780RM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N3 PIC 9(3) VALUE 5.
       01 N5 PIC 9(3) VALUE 123.
       01 X3 PIC X(3) VALUE "5".
       PROCEDURE DIVISION.
       P1.
           IF N3 (1:3) = 5 DISPLAY "RM=5 YES" ELSE DISPLAY "RM=5 NO".
           IF N3 (2:2) = 5 DISPLAY "RM2=5 YES"
               ELSE DISPLAY "RM2=5 NO".
           IF N5 (1:3) > 5 DISPLAY "RM>5 YES" ELSE DISPLAY "RM>5 NO".
           IF N3 (1:3) = X3 DISPLAY "RM=X3 YES"
               ELSE DISPLAY "RM=X3 NO".
           IF N3 (1:3) = ZERO DISPLAY "RM=ZERO YES"
               ELSE DISPLAY "RM=ZERO NO".
           IF N3 (1:3) = "005" DISPLAY "RM=LIT YES"
               ELSE DISPLAY "RM=LIT NO".
           IF N3 (1:3) = N3 DISPLAY "RM=N3 YES"
               ELSE DISPLAY "RM=N3 NO".
           EVALUATE N3 (1:3)
               WHEN 5 DISPLAY "EV 5"
               WHEN OTHER DISPLAY "EV OTHER"
           END-EVALUATE.
           GOBACK.
       END PROGRAM PB5780RM.
      *>--- test
      *> id: pb170-refmod-alphanumeric-bound
      *> rules: [SR-8.4.3.3.3-4]
      *> portable: unverified
      *>---
      *> ISO 8.4.3.3.3 syntax rule 4: "Leftmost-position and length shall be
      *> arithmetic expressions" - the reference-modification twin of the
      *> subscript rule, reached through the IDENTICAL ResolveSubscriptName ->
      *> PositionRead path, and unscreened for the same reason.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB170N5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XE PIC X(4) VALUE "0002".
       01 W  PIC X(5) VALUE "ABCDE".
       01 R  PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           MOVE W(XE:2) TO R
           STOP RUN.
      *>--- test
      *> id: pb170-refmod-index-name
      *> rules: [SR-8.4.3.3.3-4]
      *> portable: unverified
      *>---
      *> ISO 13.18.38.3 syntax rule 7 lists "as a subscript" among the five
      *> contexts that may reference an index-name and does NOT list a
      *> reference-modification position. ResolveSubscriptName's index-name fast
      *> path returned the index field regardless of the position, so W(IX:2)
      *> compiled clean. ONE renderer, TWO positions, ONE answer - the two-arm
      *> shape again.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB170N6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W  PIC X(5) VALUE "ABCDE".
       01 R  PIC X(2).
       01 T.
          05 E PIC X OCCURS 3 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN.
           SET IX TO 2
           MOVE W(IX:2) TO R
           STOP RUN.
