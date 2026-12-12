      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb979_unstring_receiver_size
      *> rules: [GR-14.9.48.4-5, GR-14.9.48.4-8, GR-14.9.48.4-11, GR-14.9.48.4-12, GR-14.9.48.4-13]
      *> accept: [85, 2002]
      *>---
      *> kb/Work PB979 - UNSTRING's receiving areas, stored "according to the rules for the MOVE
      *> statement" (ISO 14.9.48.4 GR11 c) and examined over "the size of the current receiving area"
      *> (GR11 b). Before the fix a reference-modified receiver without DELIMITED BY was staged as
      *> "not implemented" (COBOL1756) and aborted the run unit. Every value is derived from the rules:
      *>
      *> RM1  S = "ABCDEFGHIJ", R = "********": INTO R(2:3) R(6:2) - GR11 b) examines the slice's size,
      *>      3 then 2 ("ABC", "DE"); "FGHIJ" is unexamined with every area acted upon: GR15 b) overflow.
      *>      -> R = "*ABC*DE*", OVF.
      *> RM2  WITH POINTER P = 4 INTO R(1:4) - four characters from position 4 ("DEFG"); GR13 leaves
      *>      P = 4 + 4 = 8; "HIJ" remains: overflow. -> R = "DEFG*DE*", P = 8, OVF.
      *> RM3  DELIMITED BY "," INTO R(2:3) over "HELLO,X" - "HELLO" moved into a 3-position unique item
      *>      (8.4.3.3.4 GR6) by the alphanumeric MOVE: truncated on the right -> R = "DHEL*DE*".
      *> SEP  N2 PIC S9(3) SIGN LEADING SEPARATE over "1234567": GR11 b) "one less than the size" -> 3
      *>      characters, "123" -> +123; X3 takes the next 3, "456"; "7" remains: overflow.
      *> GR8  "12,,34" DELIMITED BY "," INTO N1 N3 N4 A1 (N3 = 999, A1 = "XXX" before): two contiguous
      *>      delimiters ZERO-fill a numeric receiver and N4 takes "34" -> 12 0 34; A1 is not acted
      *>      upon (the sender is exhausted, GR11 g) and keeps "XXX".
      *> GR8A the same into A2 A3 AJ (A3 = "YYY" before) -> A2 "12 ", A3 spaces (GR8), AJ JUSTIFIED
      *>      RIGHT right-aligns "34" (14.9.25.4 GR6 c) -> "   34".
      *> DLM  "AB;CD" DELIMITED BY ";" INTO A2 DELIMITER IN R(8:1) A3 DELIMITER IN R(1:1) - the first
      *>      delimiter ";" lands in R(8:1); the second area ends at the end of the sender, so GR11 d)
      *>      space-fills R(1:1) -> A2 "AB ", A3 "CD ", R = " HEL*DE;" (from RM3's "DHEL*DE*").
      *> GRP  INTO G (G1 X(2), G2 X(3)): a group's size is its 5 character positions -> "ABCDE".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB979UNSTRSIZE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S   PIC X(10) VALUE "ABCDEFGHIJ".
       01 S2  PIC X(7)  VALUE "HELLO,X".
       01 S3  PIC X(7)  VALUE "1234567".
       01 S4  PIC X(6)  VALUE "12,,34".
       01 S5  PIC X(5)  VALUE "AB;CD".
       01 R   PIC X(8)  VALUE ALL "*".
       01 P   PIC 99    VALUE 4.
       01 N1  PIC 9(3).
       01 N2  PIC S9(3) SIGN LEADING SEPARATE.
       01 N3  PIC 9(3)  VALUE 999.
       01 N4  PIC 9(3).
       01 X3  PIC X(3).
       01 A1  PIC X(3)  VALUE "XXX".
       01 A2  PIC X(3).
       01 A3  PIC X(3)  VALUE "YYY".
       01 AJ  PIC X(5)  JUSTIFIED RIGHT.
       01 G.
          05 G1 PIC X(2).
          05 G2 PIC X(3).
       01  P-E PIC Z9.
       01  N2-E PIC +999.
       01  N1-E PIC ZZ9.
       01  N3-E PIC ZZ9.
       01  N4-E PIC ZZ9.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           UNSTRING S INTO R(2:3) R(6:2)
               ON OVERFLOW DISPLAY "RM1  [" R "] OVF"
               NOT ON OVERFLOW DISPLAY "RM1  [" R "] NO-OVF"
           END-UNSTRING
           UNSTRING S INTO R(1:4) WITH POINTER P
               ON OVERFLOW
               MOVE P TO P-E
               DISPLAY "RM2  [" R "] " P-E " OVF"
               NOT ON OVERFLOW
               MOVE P TO P-E
               DISPLAY "RM2  [" R "] " P-E " NO-OVF"
           END-UNSTRING
           UNSTRING S2 DELIMITED BY "," INTO R(2:3)
           DISPLAY "RM3  [" R "]"
           UNSTRING S3 INTO N2 X3
               ON OVERFLOW
               MOVE N2 TO N2-E
               DISPLAY "SEP  " N2-E " [" X3 "] OVF"
           END-UNSTRING
           UNSTRING S4 DELIMITED BY "," INTO N1 N3 N4 A1
           MOVE N1 TO N1-E
           MOVE N3 TO N3-E
           MOVE N4 TO N4-E
           DISPLAY "GR8  " N1-E " " N3-E " " N4-E " [" A1 "]"
           UNSTRING S4 DELIMITED BY "," INTO A2 A3 AJ
           DISPLAY "GR8A [" A2 "] [" A3 "] [" AJ "]"
           UNSTRING S5 DELIMITED BY ";" INTO A2 DELIMITER IN R(8:1)
               A3 DELIMITER IN R(1:1)
           DISPLAY "DLM  [" A2 "] [" A3 "] [" R "]"
           UNSTRING S INTO G
               ON OVERFLOW DISPLAY "GRP  [" G "] OVF"
           END-UNSTRING
           EXIT PROGRAM.
       END PROGRAM PB979UNSTRSIZE.
      *>--- test
      *> id: l1c35_unstring_tallying_accessed
      *> rules: [GR-14.9.48.4-6, GR-14.9.48.4-14]
      *> accept: [85, 2002]
      *>---
      *> ISO §2023:14.9.48.4 GR6 + GR14 — TALLYING counts receivers accessed
      *> GR6: "The data item referenced by identifier-8 is a counter
      *>   that is
      *> incremented by 1 for each occurrence of the data item
      *>   referenced by
      *> identifier-4 accessed during the UNSTRING operation."
      *> OK  §2023:14.9.48.4 GR6  (General rules)
      *> GR14: "... the content of the data item referenced by
      *>   identifier-8
      *> contains a value equal to its value at the beginning of the
      *> execution of the statement plus a value equal to the number of
      *> identifier-4 receiving data items accessed during execution of
      *>   the
      *> statement."
      *> OK  §2023:14.9.48.4 GR14  (General rules)
      *> Which receivers are accessed:
      *> OK  §2023:14.9.48.4 GR11g "... is repeated until either all the
      *>     characters are exhausted in the data item referenced by
      *>     identifier-1, or until there are no more receiving areas"
      *>     (its "12b through 12f" cross-reference is a typo for
      *>       11b-11f)
      *> OK  §2023:14.9.48.4 GR15b "all receiving areas have been acted
      *>   upon,
      *>     and the data item referenced by identifier-1 contains
      *>     characters that have not been examined"
      *> OK  §2023:14.9.48.4 GR11b "If the DELIMITED BY phrase is not
      *>   specified,
      *>     the number of characters examined is equal to the size of
      *>       the
      *>     current receiving area"
      *> 15 a) (pointer < 1) is an overflow at initiation: nothing is
      *>   moved.
      *> Derivation (receivers X1..X4 PIC XX preset to "zz"):
      *> T1 T=05  "AA,BB,CC" BY "," INTO X1 X2 X3: 3 accessed -> 5+3 =
      *>   8.
      *> T2 T=00  "AA,BB" INTO X1..X4: S exhausted after X2 -> 2; X3
      *>   and
      *>          X4 not accessed and keep "zz".
      *> T3 T=07  "AB,CD," INTO X1 X2 X3: the trailing "," is the last
      *>          character, so S is exhausted after X2 -> 7+2 = 9, X3
      *>            zz.
      *> T4 T=04  WITH POINTER 0: overflow at initiation (15a), no
      *>   receiver
      *>          accessed -> 4, OVF.
      *> T5 T=00  "A,B,C" INTO X1 X2: both accessed, "C" unexamined ->
      *>          overflow (15b) -> 2, OVF.
      *> T6 T=00  "ABCDEFG" without DELIMITED BY INTO Y1 Y2 Y3 (PIC
      *>   X(3)):
      *>          3 characters each, Y3 gets "G" -> 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C35C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S8 PIC X(8) VALUE "AA,BB,CC".
       01 S5 PIC X(5) VALUE "AA,BB".
       01 S6 PIC X(6) VALUE "AB,CD,".
       01 S5B PIC X(5) VALUE "A,B,C".
       01 S7 PIC X(7) VALUE "ABCDEFG".
       01 X1 PIC XX.
       01 X2 PIC XX.
       01 X3 PIC XX.
       01 X4 PIC XX.
       01 Y1 PIC X(3).
       01 Y2 PIC X(3).
       01 Y3 PIC X(3).
       01 T  PIC 99.
       01 P  PIC 99.
       01  T-E PIC Z9.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           MOVE 5 TO T
           PERFORM PRESET
           UNSTRING S8 DELIMITED BY "," INTO X1 X2 X3 TALLYING IN T
           END-UNSTRING
           MOVE T TO T-E
           DISPLAY "T1 T=" T-E " [" X1 X2 X3 "]"
           MOVE 0 TO T
           PERFORM PRESET
           UNSTRING S5 DELIMITED BY "," INTO X1 X2 X3 X4 TALLYING IN T
           END-UNSTRING
           MOVE T TO T-E
           DISPLAY "T2 T=" T-E " [" X1 X2 X3 X4 "]"
           MOVE 7 TO T
           PERFORM PRESET
           UNSTRING S6 DELIMITED BY "," INTO X1 X2 X3 TALLYING IN T
           END-UNSTRING
           MOVE T TO T-E
           DISPLAY "T3 T=" T-E " [" X1 X2 X3 "]"
           MOVE 4 TO T
           MOVE 0 TO P
           PERFORM PRESET
           UNSTRING S8 DELIMITED BY "," INTO X1 X2
               WITH POINTER P TALLYING IN T
               ON OVERFLOW DISPLAY "T4 OVF"
           END-UNSTRING
           MOVE T TO T-E
           DISPLAY "T4 T=" T-E " [" X1 X2 "]"
           MOVE 0 TO T
           PERFORM PRESET
           UNSTRING S5B DELIMITED BY "," INTO X1 X2 TALLYING IN T
               ON OVERFLOW DISPLAY "T5 OVF"
           END-UNSTRING
           MOVE T TO T-E
           DISPLAY "T5 T=" T-E " [" X1 X2 "]"
           MOVE 0 TO T
           UNSTRING S7 INTO Y1 Y2 Y3 TALLYING IN T
           END-UNSTRING
           MOVE T TO T-E
           DISPLAY "T6 T=" T-E " [" Y1 Y2 Y3 "]"
           EXIT PROGRAM.
       PRESET.
           MOVE "zz" TO X1 X2 X3 X4.
       END PROGRAM L1C35C.
      *>--- test
      *> id: pb3226_unstring_symbolic_delimiter
      *> rules: [GR-14.9.48.4-7, GR-14.9.48.4-8]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB3226 - a bare symbolic-character delimiter is a figurative constant WITHOUT the word ALL
      *> (12.3.7.4 GR11 a): ONE occurrence of its character. UNSTRING DELIMITED BY symbolic-character ran as
      *> DELIMITED BY ALL, so contiguous delimiters collapsed into one and every later receiver shifted.
      *>
      *> ISO 14.9.48.4 GR7: "When the ALL phrase is specified, one occurrence or two or more contiguous
      *> occurrences of literal-1 (figurative constant or not) ... are treated as if they were only one
      *> occurrence" - the collapse belongs to the ALL phrase alone.
      *> ISO 14.9.48.4 GR8: "When any examination encounters two contiguous delimiters, the current receiving
      *> area shall be space-filled if it is described as alphabetic, alphanumeric, or national; or
      *> zero-filled if it is described as numeric."
      *>
      *> SYMBOLIC CHARACTERS COMMA-CH IS 45 names the character at ordinal position 45 of the native
      *> collating sequence, the comma. The sender "A,,12" holds A, two commas, 1, 2.
      *>   L1 DELIMITED BY COMMA-CH (no ALL): receivers X1 / N2 / X3 take "A", the empty field between the
      *>      two commas (N2 is numeric, so zero-filled: 00) and "12" -> [A  ][ 0][12 ].
      *>   L2 DELIMITED BY ",": the same statement over the literal - the same result.
      *>   L3 DELIMITED BY ALL COMMA-CH: the two commas are ONE delimiter, so X1 = "A", N2 = 12 and X3
      *>      is not accessed (it keeps its previous content) -> [A  ][12][zzz].
      *>   L4 DELIMITED BY ALL ",": the same as L3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3226P1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS COMMA-CH IS 45.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC PIC X(5) VALUE "A,,12".
       01 X1 PIC X(3).
       01 N2 PIC 99.
       01 X3 PIC X(3).
       01  N2-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "zzz" TO X1 X3
           MOVE 99 TO N2
           UNSTRING SRC DELIMITED BY COMMA-CH INTO X1 N2 X3
           MOVE N2 TO N2-E
           DISPLAY "L1 [" X1 "][" N2-E "][" X3 "]"
           MOVE "zzz" TO X1 X3
           MOVE 99 TO N2
           UNSTRING SRC DELIMITED BY "," INTO X1 N2 X3
           MOVE N2 TO N2-E
           DISPLAY "L2 [" X1 "][" N2-E "][" X3 "]"
           MOVE "zzz" TO X1 X3
           MOVE 99 TO N2
           UNSTRING SRC DELIMITED BY ALL COMMA-CH INTO X1 N2 X3
           MOVE N2 TO N2-E
           DISPLAY "L3 [" X1 "][" N2-E "][" X3 "]"
           MOVE "zzz" TO X1 X3
           MOVE 99 TO N2
           UNSTRING SRC DELIMITED BY ALL "," INTO X1 N2 X3
           MOVE N2 TO N2-E
           DISPLAY "L4 [" X1 "][" N2-E "][" X3 "]"
           EXIT PROGRAM.
       END PROGRAM PB3226P1.
      *>--- test
      *> id: l1c35_unstring_zero_length_delimiter
      *> rules: [GR-14.9.48.4-9]
      *> accept: [2014]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.48.4 GR9 — a zero-length delimiter item is ignored
      *> "If the data item referenced by identifier-2 or identifier-3 is
      *>   a
      *> zero-length item, that delimiter is ignored. When neither
      *>   literal-1
      *> nor literal-2 is specified and all data items referenced by
      *> identifier-2 and identifier-3 are zero-length items, it is as
      *>   if the
      *> DELIMITED phrase were not specified."  (sentences 3-4;
      *>   sentences
      *> 1-2 are pinned by 85/l1c35_unstring_multichar_delimiter)
      *> OK  §2023:14.9.48.4 GR9  (General rules)
      *> Edition: a zero-length item needs a DYNAMIC LENGTH elementary
      *>   item
      *> (constructs.json dynamic-length-item-2014, introducedIn 2014).
      *> OK  §2023:8.6.4 "If no VALUE clause is specified, the length of that
      *>   item
      *>     in its initial state is zero."  (Z and Z2 below)
      *> OK  §2023:14.9.48.4 GR8 "When any examination encounters two
      *>   contiguous
      *>     delimiters, the current receiving area shall be
      *>       space-filled"
      *> OK  §2023:14.9.48.4 GR11b "If the DELIMITED BY phrase is not
      *>   specified,
      *>     the number of characters examined is equal to the size of
      *>       the
      *>     current receiving area"
      *> OK  §2023:14.9.48.4 GR15b overflow: "all receiving areas have been
      *>   acted
      *>     upon, and the data item referenced by identifier-1 contains
      *>     characters that have not been examined"
      *> OK  §2023:14.9.48.4 GR16e "The NOT ON OVERFLOW phrase, if
      *>   specified, is
      *>     ignored."
      *> Derivation. S = "AB,,CD;EF" (9 chars); A1..A3 PIC X(4) preset
      *> "****"; P = 1, T = 0 before each statement.
      *> ZA DELIMITED BY Z OR ",": Z ignored, "," is the only delimiter.
      *>    A1 "AB  "; the next character is "," again (two contiguous
      *>    delimiters) -> A2 "    "; A3 takes "CD;EF" truncated ->
      *>      "CD;E";
      *>    9 characters examined -> P = 10; 3 receivers -> T = 3; NOT.
      *>    A zero-length delimiter treated as matching would empty A1.
      *> ZB DELIMITED BY Z OR Z2 (all identifiers zero-length, no
      *>   literal):
      *>    as if DELIMITED were absent -> 4 characters per area: A1
      *>      "AB,,",
      *>    A2 "CD;E"; "F" not examined with all areas acted upon -> P =
      *>      9,
      *>    T = 2, overflow: ZB OVF (NOT ignored). Treating the phrase
      *>      as
      *>    present-but-never-matching would give A1 "AB,,", A2 "****",
      *>    P = 10 and NOT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C35E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S  PIC X(9) VALUE "AB,,CD;EF".
       01 Z  PIC X DYNAMIC LENGTH LIMIT IS 8.
       01 Z2 PIC X DYNAMIC LENGTH LIMIT IS 8.
       01 A1 PIC X(4).
       01 A2 PIC X(4).
       01 A3 PIC X(4).
       01 P  PIC 99.
       01 T  PIC 9.
       PROCEDURE DIVISION.
           PERFORM PRESET
           UNSTRING S DELIMITED BY Z OR ","
               INTO A1 A2 A3 WITH POINTER P TALLYING IN T
               ON OVERFLOW DISPLAY "ZA OVF"
               NOT ON OVERFLOW DISPLAY "ZA NOT"
           END-UNSTRING
           DISPLAY "ZA [" A1 "][" A2 "][" A3 "] P=" P " T=" T
           PERFORM PRESET
           UNSTRING S DELIMITED BY Z OR Z2
               INTO A1 A2 WITH POINTER P TALLYING IN T
               ON OVERFLOW DISPLAY "ZB OVF"
               NOT ON OVERFLOW DISPLAY "ZB NOT"
           END-UNSTRING
           DISPLAY "ZB [" A1 "][" A2 "] P=" P " T=" T
           GOBACK.
       PRESET.
           MOVE "****" TO A1 A2 A3
           MOVE 1 TO P
           MOVE 0 TO T.
       END PROGRAM L1C35E.
      *>--- test
      *> id: l1c35_unstring_multichar_delimiter
      *> rules: [GR-14.9.48.4-9, 1985-GR-VI.6.27.4-11]
      *> accept: [85]
      *>---
      *> ISO §2023:14.9.48.4 GR9 — a multi-character delimiter is contiguous,
      *>   ordered
      *> "Each literal-1 or the data item referenced by identifier-2
      *>   represents
      *> one delimiter. When a delimiter contains two or more
      *>   characters, all
      *> of the characters shall be present in contiguous positions of
      *>   the
      *> sending item, and in the order given, to be recognized as a
      *> delimiter."  (sentences 1-2; the zero-length sentences 3-4 are
      *> pinned by 2014/l1c35_unstring_zero_length_delimiter)
      *> OK  §2023:14.9.48.4 GR9  (General rules)
      *> OK  §2023:14.9.48.4 GR11d delimiter moved to identifier-5 by MOVE;
      *>   at the
      *>     end of identifier-1, identifier-5 is space filled.
      *> OK  §2023:14.9.48.4 GR11e COUNT = characters examined, excluding
      *>   the
      *>     delimiter.
      *> Derivation. S = "XBAYABZA-B" (10 chars), R1..R3 PIC X(5) preset
      *> "*****", D1..D3 PIC XX preset "##".
      *> M1 DELIMITED BY "AB": "BA" at 2-3 is the wrong order and "A-B"
      *>   at
      *>    8-10 is not contiguous; the only delimiter is "AB" at 5-6.
      *>    R1 = "XBAY " D1 = "AB" C1 = 4; R2 = "ZA-B " D2 = "  " (end
      *>      of S)
      *>    C2 = 4; S is exhausted (GR11g), so R3/D3/C3 keep their
      *>      preset
      *>    "*****", "##", 9.
      *>    An implementation matching any single character of the
      *>    delimiter, or either order, would split at position 2.
      *> M2 the same with the delimiter in identifier-2 W-AB = "AB" over
      *>    T = "12AB34A": R1 = "12   " C1 = 2, R2 = "34A  " C2 = 3 (the
      *>    final lone "A" is not the delimiter), R3 "*****" C3 9.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C35D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S    PIC X(10) VALUE "XBAYABZA-B".
       01 T    PIC X(7) VALUE "12AB34A".
       01 W-AB PIC XX VALUE "AB".
       01 R1 PIC X(5).
       01 R2 PIC X(5).
       01 R3 PIC X(5).
       01 D1 PIC XX.
       01 D2 PIC XX.
       01 D3 PIC XX.
       01 C1 PIC 9.
       01 C2 PIC 9.
       01 C3 PIC 9.
       01  C1-E PIC X.
       01  C2-E PIC X.
       01  C3-E PIC X.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           PERFORM PRESET
           UNSTRING S DELIMITED BY "AB"
               INTO R1 DELIMITER IN D1 COUNT IN C1
                    R2 DELIMITER IN D2 COUNT IN C2
                    R3 DELIMITER IN D3 COUNT IN C3
           END-UNSTRING
           MOVE C1 TO C1-E
           MOVE C2 TO C2-E
           MOVE C3 TO C3-E
           DISPLAY "M1 [" R1 "][" D1 "]" C1-E " [" R2 "][" D2 "]" C2-E
                   " [" R3 "][" D3 "]" C3-E
           PERFORM PRESET
           UNSTRING T DELIMITED BY W-AB
               INTO R1 COUNT IN C1
                    R2 COUNT IN C2
                    R3 COUNT IN C3
           END-UNSTRING
           MOVE C1 TO C1-E
           MOVE C2 TO C2-E
           MOVE C3 TO C3-E
           DISPLAY "M2 [" R1 "]" C1-E " [" R2 "]" C2-E " [" R3 "]" C3-E
           EXIT PROGRAM.
       PRESET.
           MOVE "*****" TO R1 R2 R3
           MOVE "##" TO D1 D2 D3
           MOVE 9 TO C1 C2 C3.
       END PROGRAM L1C35D.
      *>--- test
      *> id: pb155-unstring-edited-sender
      *> rules: [SR-14.9.48.3-2]
      *> portable: unverified
      *>---
      *> ISO 14.9.48.3 SR2: the UNSTRING sender shall be CATEGORY
      *> alphanumeric or national. An alphanumeric-edited item is
      *> category alphanumeric-edited - a distinct category - and the
      *> old screen's shape (no EditMask test) passed it (kb/Work
      *> PB155's sweep of the edited-category pattern).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB155N4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XE PIC XXBXX VALUE "AB CD".
       01 R PIC X(5).
       PROCEDURE DIVISION.
       MAIN.
           UNSTRING XE INTO R
           STOP RUN.
      *>--- test
      *> id: pb155-unstring-numeric-delimiter
      *> rules: [SR-14.9.48.3-2]
      *> portable: unverified
      *>---
      *> ISO 14.9.48.3 SR2 names identifier-1, -2, -3 AND -5 in one
      *> sentence: category alphanumeric or national. The sweep that
      *> screened the sender left a numeric DELIMITED BY operand
      *> binding clean (kb/Work PB155).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB155NA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(6) VALUE "A1B2C3".
       01 ND PIC 9(3) VALUE 1.
       01 R PIC X(6).
       PROCEDURE DIVISION.
       MAIN.
           UNSTRING S DELIMITED BY ND INTO R
           STOP RUN.
      *>--- test
      *> id: pb4305-unstring-sender-reference-modified-at-85
      *> rules: [SR-14.9.48.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB4305 - the edition half of
      *>   pb4305_unstring_sender_reference_modified_2002. COBOL-85 did
      *>   not allow a reference-modified UNSTRING sending operand
      *>   (2002 Annex F.2 item 139). Expected: COBOL0900 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4305NUS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(10) VALUE "AB,CD,EF  ".
       01 A PIC X(2).
       01 B PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           UNSTRING S (1:5) DELIMITED BY "," INTO A B
           STOP RUN.
      *>--- test
      *> id: pb4305_unstring_sender_reference_modified_2002
      *> rules: [SR-14.9.48.3-2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4305 - 14.9.48.3 SR2 asks only the category of
      *>   identifier-1, which may be reference modified (2002 Annex
      *>   F.2 item 139). S (1:5) is "AB,CD", split at the comma.
      *>   Expected: "AB" and "CD" shown as "ABCD". It fails if the
      *>   sender is refused or the whole of S is split.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4305US.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(10) VALUE "AB,CD,EF  ".
       01 A PIC X(2).
       01 B PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           UNSTRING S (1:5) DELIMITED BY "," INTO A B
           DISPLAY A B
           GOBACK.
       END PROGRAM PB4305US.
      *>--- test
      *> id: pb5194-unstring-function-sender-reference-modified-at-85
      *> rules: [SR-14.9.48.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5194 - the edition half of pb5194_unstring_function_sender_reference_modified_2002.
      *> §1985:VI.6.27.3 SR7: "Identifier-1 must not be reference modified." The bar is on the operand, so a
      *> reference-modified function-identifier is refused as the data-name form is. Expected: COBOL0900 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5194NUS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SRC PIC X(7) VALUE "ab,cd,e".
       01  T1 PIC X(5).
       01  T2 PIC X(5).
       PROCEDURE DIVISION.
       P1.
           UNSTRING FUNCTION UPPER-CASE (SRC) (4:4) DELIMITED BY ","
               INTO T1 T2.
           STOP RUN.
      *>--- test
      *> id: pb5194_unstring_function_sender_reference_modified_2002
      *> rules: [SR-14.9.48.3-2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5194 - a reference-modified function-identifier as the UNSTRING sending operand. 14.9.48.3 SR2
      *> asks only the category of identifier-1 (2002 Annex F.2 item 139 lifted the COBOL-85 bar, §1985:VI.6.27.3
      *> SR7 "Identifier-1 must not be reference modified"). FUNCTION UPPER-CASE (SRC) is "AB,CD,E" and (4:4) is
      *> "CD,E", split at the comma into T1 = "CD" and T2 = "E" (each space-filled to five characters).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5194US.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SRC PIC X(7) VALUE "ab,cd,e".
       01  T1 PIC X(5).
       01  T2 PIC X(5).
       PROCEDURE DIVISION.
       P1.
           UNSTRING FUNCTION UPPER-CASE (SRC) (4:4) DELIMITED BY ","
               INTO T1 T2.
           DISPLAY "[" T1 "][" T2 "]".
           GOBACK.
       END PROGRAM PB5194US.
      *>--- test
      *> id: pb5615-alphabetic-operands-refused
      *> rules: [SR-14.9.48.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5615 - §2023:14.9.48.3 SR2: "Identifier-1,
      *>   identifier-2, identifier-3, and identifier-5 shall reference
      *>   data items of category alphanumeric or national." NM is PIC A,
      *>   a category of its own (§2023:8.5.2.1 Table 2), and from
      *>   COBOL-2014 no sentence treats it as alphanumeric (§2014:E.2).
      *>   Expected: COBOL1651 at 2014 and 2023 (the UNSTRING sender);
      *>   the 2002 twin pb5615-alphabetic-operands-2002 accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5615OR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NM  PIC A(8) VALUE "NOSUCHPG".
       01  P1  PIC X(4).
       01  P2  PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           UNSTRING NM DELIMITED BY "S" INTO P1 P2
           STOP RUN.
