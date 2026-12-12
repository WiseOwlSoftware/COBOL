      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VI_5_12_2
      *> rules: [1985-FMT-VI.5.12.2]
      *> accept: [85]
      *>---
      *> §1985:VI.5.12.2 (THE SIGN CLAUSE), the general format
      *>   [ SIGN IS ] { LEADING | TRAILING } [ SEPARATE CHARACTER ]
      *> grants SIGN and IS as optional words, either position, and the
      *> SEPARATE phrase with or without CHARACTER. Each item below writes
      *> one of those forms; the program must translate and run at 85
      *> (kb/Work PB5740: a general format is witnessed by an accepted
      *> case, never by refusals alone). Expected values:
      *> - no SEPARATE (N1-N3): the item keeps its value through
      *>   arithmetic (§1985:VI.5.12.4 GR7, conversion is automatic); the
      *>   sign's representation is the implementor's (GR5 c), so only
      *>   the value is compared.
      *> - SEPARATE (N4-N7): §1985:VI.5.12.4 GR6 a and c, "The operational
      *>   signs for positive and negative are the standard data format
      *>   characters" '+' and '-', in the leading or trailing character
      *>   position: -12 is "-012" leading, "012-" trailing; +7 trailing
      *>   is "007+".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIGNFMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  N1 PIC S9(3) LEADING.
       01  G2.
           05  N2 PIC S9(3) SIGN TRAILING.
       01  G3.
           05  N3 PIC S9(3) SIGN IS LEADING.
       01  G4.
           05  N4 PIC S9(3) LEADING SEPARATE.
       01  G5.
           05  N5 PIC S9(3) SIGN TRAILING SEPARATE CHARACTER.
       01  G6.
           05  N6 PIC S9(3) SIGN IS LEADING SEPARATE CHARACTER.
       01  G7.
           05  N7 PIC S9(3) TRAILING SEPARATE.
       01  OK PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P0.
           MOVE -12 TO N1 N2 N3.
           ADD 1 TO N1 N2 N3.
           IF N1 = -11 AND N2 = -11 AND N3 = -11
               DISPLAY "OK   EMBEDDED SIGN VALUES"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL EMBEDDED SIGN VALUES"
           END-IF.
           MOVE -12 TO N4 N5 N6.
           MOVE 7 TO N7.
           DISPLAY "N4 [" G4 "]".
           DISPLAY "N5 [" G5 "]".
           DISPLAY "N6 [" G6 "]".
           DISPLAY "N7 [" G7 "]".
           IF G4 = "-012" AND G5 = "012-" AND G6 = "-012"
              AND G7 = "007+"
               DISPLAY "OK   SEPARATE SIGN POSITIONS"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL SEPARATE SIGN POSITIONS"
           END-IF.
           IF OK = 1 DISPLAY "PASS" ELSE DISPLAY "FAIL".
           EXIT PROGRAM.
       END PROGRAM SIGNFMT.
      *>--- test
      *> id: g85_f08_05
      *> rules: [1985-GR-VI.5.12.4-1]
      *> accept: [85]
      *>---
      *> §1985:VI.5.12.4 GR1 - the SIGN clause specifies the position
      *> and mode of the operational sign "for the numeric data
      *> description entry to which it applies, or for each numeric data
      *> description entry subordinate to the group to which it
      *> applies", and "applies only to numeric data description entries
      *> whose PICTURE contains the character 'S'".  SEPARATE is used so
      *> the mode is the standard '+'/'-' of §1985:VI.5.12.4 GR6c and
      *> the image is not implementor-defined.
      *> Expected (derived):
      *>   G (SIGN LEADING SEPARATE): A S9(3) -12 -> "-012"; B 9(3) 7
      *>     has no
      *>   'S', the clause does not apply -> "007" (3 positions); C S99
      *>     +5,
      *>   two levels below G -> "+05".  G = "-012007+05".
      *>   GD: D S99 SIGN TRAILING SEPARATE -3 (elementary entry) ->
      *>     "03-".
      *> A leg fails if the group clause misses a subordinate (C),
      *> touches the unsigned B, or the elementary clause is ignored.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0805.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G                  SIGN IS LEADING SEPARATE CHARACTER.
           05  A              PIC S9(3) VALUE -12.
           05  B              PIC 9(3) VALUE 7.
           05  H.
               10  C          PIC S99 VALUE +5.
       01  GD.
           05  D              PIC S99 SIGN IS TRAILING SEPARATE
                              CHARACTER VALUE -3.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "G=[" G "]".
           DISPLAY "GD=[" GD "]".
           EXIT PROGRAM.
       END PROGRAM G85F0805.
      *>--- test
      *> id: g85_bf11_06
      *> rules: [1985-GR-VI.5.12.4-2, 1985-GR-VI.5.12.4-3]
      *> accept: [85]
      *>---
      *> §1985:VI.5.12.4 GR2 - "If a SIGN clause is specified in a group
      *> item subordinate to a group item for which a SIGN clause is
      *> specified, the SIGN clause specified in the subordinate group
      *> item takes precedence for that subordinate group item."
      *> §1985:VI.5.12.4 GR3 - "... the SIGN clause specified in the
      *> subordinate elementary numeric data description entry takes
      *> precedence for that elementary numeric data item."
      *> Every clause is SEPARATE, so GR6a and GR6c fix the whole image:
      *> the sign is its own leading or trailing character, '+' or '-'.
      *> G carries LEADING SEPARATE; SUB (a group under G) TRAILING.
      *>   S1 (in SUB, no clause): GR2 gives SUB's clause, -12 = "012-".
      *>   S2 (in SUB, own LEADING): GR3 gives its own, -12 = "-012".
      *>   S3 (in G, no clause): G's clause (GR1), -12 = "-012".
      *>   S4 (in G, own TRAILING): GR3, +7 = "007+".
      *> Line SUB pins GR2 (and GR3 inside it), line S4 pins GR3; S3 is
      *> the control showing G's own clause still reaches its other
      *> members. Losing GR2 makes SUB read [-012-012]; losing GR3 makes
      *> SUB read [012-012-] or S4 read [+007]. The last line repeats
      *> the check on MOVE results: -345 into S1 is "345-", 678 into S4
      *> is "678+".
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. G85BF1106.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  G SIGN IS LEADING SEPARATE CHARACTER.
000600     05  SUB SIGN IS TRAILING SEPARATE.
000700         10  S1    PIC S9(3) VALUE -12.
000800         10  S2    PIC S9(3) SIGN IS LEADING SEPARATE
000900                   VALUE -12.
001000     05  S3    PIC S9(3) VALUE -12.
001100     05  S4    PIC S9(3) SIGN IS TRAILING SEPARATE VALUE +7.
001200 01  GX REDEFINES G.
001300     05  XSUB  PIC X(8).
001400     05  XS3   PIC X(4).
001500     05  XS4   PIC X(4).
001600 PROCEDURE DIVISION.
001700 MAIN-PARA.
001800     DISPLAY "SUB=[" XSUB "]".
001900     DISPLAY "S3=[" XS3 "]".
002000     DISPLAY "S4=[" XS4 "]".
002100     MOVE -345 TO S1.
002200     MOVE 678 TO S4.
002300     DISPLAY "SUB=[" XSUB "] S4=[" XS4 "]".
002400     EXIT PROGRAM.
       END PROGRAM G85BF1106.
      *>--- test
      *> id: pb6842_default_operational_sign_value_85
      *> rules: [1985-GR-VI.5.12.4-4]
      *> accept: [85]
      *>---
      *> kb/Work PB6842, the portable witness of pb803_sign_default_representation_85. §1985:VI.5.12.4 GR4
      *> (cite.py OK): "A numeric data description entry whose PICTURE contains the character 'S', but to which no
      *> optional SIGN clause applies, has an operational sign, but neither the representation, nor, necessarily, the
      *> position of the operational sign is specified by the character 'S'." So the item HAS an operational sign,
      *> whatever its place and form: the value of -123 is negative, +123 positive, and arithmetic and moves carry the
      *> sign. The program reads no sign character; every value is shown through the numeric-edited item E, a minus
      *> sign insertion picture (§1985:VI.5.9.5 GR6, cite.py OK: '-' gives a space for a positive or zero value, '-' for a negative one).
      *> N1 holds -123 with no SIGN clause, N2 with SIGN IS LEADING (the clause's default is the same latitude),
      *> N3 holds +123.
      *>   N1=-123
      *>   N2=-123
      *>   N3= 123
      *>   SIGNS-KEPT
      *> N1 < 0, N2 < 0 and N3 > 0 are true (SIGNS-KEPT). ADD 200 TO N1 makes +77, shown " 077".
      *> MOVE N2 TO U: "When an unsigned numeric item is the receiving item, the absolute value of the sending operand
      *> is moved and no operational sign is generated for the receiving item" (§1985:VI.6.19.4 GR4b.2, cite.py OK),
      *> so U holds 123.
      *>   N1+200= 077
      *>   U= 123
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6842A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC S9(3) VALUE -123.
       01 N2 PIC S9(3) SIGN IS LEADING VALUE -123.
       01 N3 PIC S9(3) VALUE 123.
       01 U  PIC 9(3).
       01 E  PIC -999.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE N1 TO E
           DISPLAY "N1=" E
           MOVE N2 TO E
           DISPLAY "N2=" E
           MOVE N3 TO E
           DISPLAY "N3=" E
           IF N1 < 0 AND N2 < 0 AND N3 > 0
              DISPLAY "SIGNS-KEPT"
           ELSE
              DISPLAY "SIGNS-LOST"
           END-IF
           ADD 200 TO N1
           MOVE N1 TO E
           DISPLAY "N1+200=" E
           MOVE N2 TO U
           MOVE U TO E
           DISPLAY "U=" E
           EXIT PROGRAM.
       END PROGRAM PB6842A.
      *>--- test
      *> id: g85_f08_06
      *> rules: [1985-GR-VI.5.12.4-5]
      *> accept: [85]
      *>---
      *> kb/Work PB6904: portable. L and T carry SIGN LEADING and SIGN
      *> TRAILING, so GR4 (no SIGN clause applies) does not govern them:
      *> without SEPARATE "The operational sign will be presumed to be
      *> associated with the leading (or, respectively, trailing) digit
      *> position" (§1985:VI.5.12.4 GR5a), and the sign-carrying
      *> character itself is never read here. The two legs that showed a
      *> reference-modified piece of a group holding L or T now compare
      *> it inside the program and DISPLAY a literal naming the outcome.
      *> §1985:VI.5.12.4 GR5 - "The letter 'S' in a PICTURE
      *> character-string is not counted in determining the size of the
      *> item" (GR5b), and "The implementor defines what constitutes
      *> valid sign(s) for data items" (GR5c, so the sign-carrying
      *> character itself is never pinned here).
      *> Expected (derived):
      *>   G1: L PIC S9(3) SIGN LEADING -123, then "|". 'S' not
      *>   counted: L is 3 positions, so G1 (4:1) = "|". The sign is on
      *>   the leading digit, so the other digit positions hold plain
      *>   digits: G1 (2:2) = "23": "L POSITIONS OK".
      *>   G2: T PIC S9(3) SIGN TRAILING -123, then "|": G2 (4:1) = "|",
      *>   G2 (1:2) = "12": "T POSITIONS OK".
      *>   L and T still hold -123: moved to S9(3) SIGN LEADING
      *>   SEPARATE (§1985:VI.6.19.4 GR4b, "Conversion of the
      *>   representation of the sign takes place as necessary"), each
      *>   is "-123" ("The operational signs for positive and negative
      *>   are the standard data format characters", §1985:VI.5.12.4
      *>   GR6c); each is NUMERIC (the sign the compiler stored is
      *>   one of its valid signs) and NEGATIVE (§1985:VI.5.12.4 GR7,
      *>   "conversion takes place automatically" for comparisons).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0806.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  L              PIC S9(3) SIGN IS LEADING VALUE -123.
           05  M1             PIC X VALUE "|".
       01  G2.
           05  T              PIC S9(3) SIGN IS TRAILING VALUE -123.
           05  M2             PIC X VALUE "|".
       01  GS.
           05  S1             PIC S9(3) SIGN IS LEADING SEPARATE.
       PROCEDURE DIVISION.
       P1.
           IF G1 (4:1) = "|" AND G1 (2:2) = "23"
               DISPLAY "L POSITIONS OK"
           ELSE
               DISPLAY "L POSITIONS WRONG".
           IF G2 (4:1) = "|" AND G2 (1:2) = "12"
               DISPLAY "T POSITIONS OK"
           ELSE
               DISPLAY "T POSITIONS WRONG".
           MOVE L TO S1.
           DISPLAY "L=[" GS "]".
           MOVE T TO S1.
           DISPLAY "T=[" GS "]".
           IF L IS NUMERIC AND L IS NEGATIVE
               DISPLAY "L NUMERIC NEGATIVE"
           ELSE
               DISPLAY "L WRONG".
           IF T IS NUMERIC AND T IS NEGATIVE
               DISPLAY "T NUMERIC NEGATIVE"
           ELSE
               DISPLAY "T WRONG".
           EXIT PROGRAM.
       END PROGRAM G85F0806.
      *>--- test
      *> id: g85_f08_07
      *> rules: [1985-GR-VI.5.12.4-6]
      *> accept: [85]
      *>---
      *> §1985:VI.5.12.4 GR6 - with SEPARATE CHARACTER: a. the sign is
      *> the leading (or trailing) character position, "this character
      *> position is not a digit position"; b. "The letter 'S' in a
      *> PICTURE character-string is counted in determining the size of
      *> the item"; c. "The operational signs for positive and negative
      *> are the standard data format characters '+' and '-',
      *> respectively."
      *> Expected (derived):
      *>   G1 = L S9(3) LEADING SEPARATE + T S9(3) TRAILING SEPARATE +
      *>     "|".
      *>   L=-12, T=45:  "-012" + "045+" + "|" = "-012045+|" (each item
      *>     4
      *>   positions: 3 digits and the sign).
      *>   L=7, T=-8:    "+007" + "008-" + "|" = "+007008-|".
      *> A leg fails on a wrong sign character, position, or width.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0807.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  L              PIC S9(3) SIGN IS LEADING SEPARATE
                              CHARACTER VALUE -12.
           05  T              PIC S9(3) SIGN IS TRAILING SEPARATE
                              CHARACTER VALUE 45.
           05  M1             PIC X VALUE "|".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "G1=[" G1 "]".
           MOVE 7 TO L.
           MOVE -8 TO T.
           DISPLAY "G1=[" G1 "]".
           EXIT PROGRAM.
       END PROGRAM G85F0807.
      *>--- test
      *> id: w85_l1_sign_signed_item_conversion
      *> rules: [1985-GR-VI.5.12.4-7]
      *> accept: [85]
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of
      *>   l1_sign_signed_item_conversion, whose rows are the
      *>   later editions' successors of the 1985 rows named in
      *>   `rules`.
      *>   §1985:VI.5.12.4 GR7 "Every numeric data description
      *>     entry whose PICTURE contains the character 'S' is a
      *>     signed"
      *> ISO §2023:13.18.52.4 GR7 — a picture containing 'S' makes the item a
      *> SIGNED item, and where a SIGN clause applies, conversion needed for
      *> computation or comparison happens AUTOMATICALLY.
      *>
      *> THE RULE. §2023:13.18.52.4 GR7: "Each numeric item whose picture
      *> character-string contains the symbol 'S' is a signed item. If a SIGN
      *> clause applies to such an item and conversion is necessary for
      *> purposes of computation or comparisons, conversion takes place
      *> automatically."
      *> Two obligations: SIGNEDNESS (the item can carry and be compared as a
      *> negative value), and AUTOMATIC CONVERSION (no source-level step is
      *> required to make two DIFFERENT sign layouts compare or combine).
      *>
      *> HOW THE SECOND OBLIGATION IS MADE OBSERVABLE. A conversion claim is
      *> vacuous unless the two operands really are stored differently, so A1
      *> and B1 carry the SAME value in two layouts that §2023:13.18.52.4 GR6
      *> defines completely and differently:
      *>   GR6 a) "The operational sign is presumed to be the leading (or,
      *>          respectively, trailing) character position of the data item
      *>          to which it applies; this character position is not a digit
      *>          position."
      *>   GR6 b) "The operational signs for positive and negative are the
      *>          basic special characters '+' and '-', respectively." (The
      *>          printed standard sets that second character as an en dash;
      *>          the basic special character it names is Table 1's "minus
      *>          sign (hyphen)", §2023:8.1.3.1 — U+002D HYPHEN-MINUS.)
      *> so A1 (LEADING SEPARATE) is [-012] and B1 (TRAILING SEPARATE) is
      *> [012-] — the sign character sits at opposite ends. Both are 4 bytes:
      *> 3 digit positions plus the separate sign character position, at one
      *> byte per character position (docs/CONFORMANCE.md DOC-A.1-209). The
      *> IMG leg prints both images, so the later legs cannot be satisfied by
      *> two items that happened to be stored identically.
      *> The unseparate (over-punch) form is deliberately avoided: its
      *> representation is the §2023:13.18.52.4 GR4 implementor determination and
      *> has no docs/CONFORMANCE.md A.1 row yet.
      *>
      *> THE LEGS.
      *> IMG — the two layouts, derived above. This leg alone would pass with
      *>       no conversion machinery at all; it exists to make EQ/NEG/SUM
      *>       non-vacuous.
      *> EQ  — GR7's COMPARISON half, and §2023:8.8.4.2.4 is the clause that makes
      *>       the conversion NECESSARY: "For operands whose class is numeric,
      *>       a comparison is made with respect to the algebraic value of the
      *>       operands regardless of the manner in which their usage is
      *>       described." Both hold -12, so YES. An implementation comparing
      *>       the stored characters answers NO — [-012] and [012-] agree in
      *>       no character position.
      *> NEG — GR7's first sentence. 'S' makes each item signed, so each holds
      *>       a genuinely negative value and A1 < 0 AND B1 < 0 is true. An
      *>       implementation storing the magnitude only answers NO.
      *> SUM — GR7's COMPUTATION half, into a THIRD layout. -12 + -12 = -24;
      *>       C1 is PIC S9(4) SIGN IS TRAILING SEPARATE, so by GR6 a) it is
      *>       4 digit positions plus a trailing sign character position and
      *>       by GR6 b) the negative sign is '-': [0024-]. Three different
      *>       sign layouts take part in one statement with no source-level
      *>       conversion written anywhere.
      *> Every image is read through a GROUP move to an alphanumeric item,
      *> which §2023:14.9.25.4 GR4 makes a byte transfer rather than a numeric
      *> conversion, so the printed characters are the stored ones.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SGN0285.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GA.
          05 A1 PIC S9(3) SIGN IS LEADING SEPARATE VALUE -12.
       01 GB.
          05 B1 PIC S9(3) SIGN IS TRAILING SEPARATE VALUE -12.
       01 GC.
          05 C1 PIC S9(4) SIGN IS TRAILING SEPARATE.
       01 XA PIC X(4).
       01 XB PIC X(4).
       01 XC PIC X(5).
       01 EQF PIC X(3).
       01 NGF PIC X(3).
       PROCEDURE DIVISION.
       MAIN.
           MOVE GA TO XA
           MOVE GB TO XB
           DISPLAY "IMG=[" XA "][" XB "]"
           MOVE "NO" TO EQF
           IF A1 = B1
               MOVE "YES" TO EQF
           END-IF
           DISPLAY "EQ=" EQF
           MOVE "NO" TO NGF
           IF A1 < 0 AND B1 < 0
               MOVE "YES" TO NGF
           END-IF
           DISPLAY "NEG=" NGF
           COMPUTE C1 = A1 + B1
           MOVE GC TO XC
           DISPLAY "SUM=[" XC "]"
           EXIT PROGRAM.
       END PROGRAM L1SGN0285.
      *>--- test
      *> id: 1985-SR-VI_5_12_3-1
      *> rules: [1985-SR-VI.5.12.3-1]
      *> portable: unverified
      *>---
      *> §1985:VI.5.12.3 SR1 (THE SIGN CLAUSE). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2422 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SGNTST.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NUM PIC 9(3) SIGN IS LEADING SEPARATE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 123 TO WS-NUM.
           DISPLAY WS-NUM.
           STOP RUN.
      *>--- test
      *> id: pb5790-sign-separate-blank-when-zero-85
      *> rules: [1985-SR-VI.5.12.3-1]
      *> accept: [85]
      *>---
      *> kb/Work PB6904: portable (review round 2, R2-2). WE is SIGN
      *> LEADING without SEPARATE, so its leading digit carries the sign
      *> and "The implementor defines what constitutes valid sign(s) for
      *> data items" (§1985:VI.5.12.4 GR5c): the character a DISPLAY of
      *> WE shows is the implementor's, and so is a comparison of it,
      *> since with BLANK WHEN ZERO "the category of the item is
      *> considered to be numeric edited" (§1985:VI.5.4.4 GR2) and it
      *> compares as a nonnumeric operand, "the numeric operand is
      *> treated as though it were moved to an elementary alphanumeric
      *> data item of the same size as the numeric data item"
      *> (§1985:VI.6.3.1.1.2 GR1). So WE is declared and stored but never
      *> read: its entry still witnesses SR1. Every line shown is a
      *> SEPARATE sign, "the standard data format characters '+' and
      *> '-'" (§1985:VI.5.12.4 GR6c), or the spaces of BLANK WHEN ZERO.
      *> kb/Work PB5790. "The SIGN clause may be specified only for a
      *> numeric data description entry whose PICTURE contains the
      *> character 'S', or a group item containing at least one such
      *> numeric data description entry" (§1985:VI.5.12.3 SR1, cite.py:
      *> OK) asks the PICTURE: S9(3) contains the S though BLANK WHEN
      *> ZERO makes the item numeric edited (§1985:VI.5.4.4 GR2), and
      *> 1985 has no rule against S beside BLANK WHEN ZERO. SEPARATE
      *> gives the sign its own leading or trailing position
      *> (§1985:VI.5.12.4 GR6a), whether the entry writes the clause or
      *> its group does (GR1); zero is nothing but spaces, the sign
      *> position too (§1985:VI.5.4.4 GR1). WE, the embedded sign, is
      *> stored, never read (kb/Work PB5191 settled how WiseOwl edits
      *> it). COBOL-2002 refuses S beside BLANK WHEN ZERO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5790W.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WL PIC S9(5) SIGN LEADING SEPARATE BLANK WHEN ZERO.
       01 WT PIC S9(3)V99 SIGN TRAILING SEPARATE BLANK WHEN ZERO.
       01 WE PIC S9(3) SIGN LEADING BLANK WHEN ZERO.
       01 G SIGN TRAILING SEPARATE.
          02 GA PIC S9(3) BLANK WHEN ZERO.
          02 GB PIC S9(3).
       PROCEDURE DIVISION.
       P0.
           MOVE -12 TO WL. DISPLAY "[" WL "]".
           MOVE 12 TO WL. DISPLAY "[" WL "]".
           MOVE 0 TO WL. DISPLAY "[" WL "]".
           MOVE -1.5 TO WT. DISPLAY "[" WT "]".
           MOVE -7 TO WE.
           MOVE 12 TO GA. MOVE -5 TO GB. DISPLAY "[" G "]".
           MOVE 0 TO GA. DISPLAY "[" G "]".
           EXIT PROGRAM.
       END PROGRAM PB5790W.
      *>--- test
      *> id: 1985-SR-VI_5_12_3-2
      *> rules: [1985-SR-VI.5.12.3-2]
      *> portable: unverified
      *>---
      *> §1985:VI.5.12.3 SR2 (THE SIGN CLAUSE). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2422 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SGNTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC S9(3) COMP SIGN LEADING SEPARATE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE -5 TO N.
           DISPLAY N.
           STOP RUN.
