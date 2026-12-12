      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb486-sign-written-twice
      *> rules: [FMT-13.18.52.2]
      *> portable: unverified
      *>---
      *> kb/Work PB486 - ISO 13.16.2 Format 1 prints [ sign-clause ] once with no
      *> ellipsis; 5.2.6.2 (cite.py OK): brackets "indicate that the syntax element
      *> contained within the brackets ... may be explicitly specified or that
      *> portion of the general format may be omitted". The second SIGN clause
      *> used to win silently and drop the SEPARATE character position.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB486SG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC S9(3) SIGN IS LEADING SEPARATE
                         SIGN IS TRAILING VALUE -12.
          05 F PIC X VALUE "|".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY G
           STOP RUN.
      *>--- test
      *> id: pb917-report-group-picture-twice
      *> rules: [FMT-13.18.52.2]
      *> portable: unverified
      *>---
      *> kb/Work PB917 - ISO 5.2.6.2 and 5.2.7 (cite.py OK on both).  13.15.2 prints [ picture-clause ] once with no ellipsis, so a report group description entry that
      *> writes PICTURE twice is non-conforming.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W13PPB917RGPICTWICE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W13PPB917RGPICTWICE.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X PIC 9 VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
      *>--- test
      *> id: pb803_sign_default_representation_85
      *> rules: [GR-13.18.52.4-4, GR-13.18.52.4-5, DOC-A.1-177, DOC-A.1-178, 1985-GR-VI.5.12.4-4, 1985-GR-XIII.3.17.4-2]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The expected output reads a
      *> signed item whose SIGN clause is absent or not SEPARATE: "the
      *> implementor will define the position and representation of the
      *> operational sign" (§1985:VI.5.12.4 GR4), so what a DISPLAY, a
      *> REDEFINES view or a byte copy shows of it is the
      *> implementor's. No portable program observes the expected
      *> lines, so the test stays out of the portable suite and WiseOwl
      *> alone runs it.
      *> ISO §2023:13.18.52.4 GR4 / GR5 b) AT COBOL-85 — the operational-sign representation and the
      *> valid sign set (Annex A.1 items 177 and 178; kb/Work PB803).
      *>
      *> ⛔ WHY AN 85 TWIN EXISTS.  The SIGN clause and the implementor's latitude over the fused
      *> sign are IDENTICAL in every edition WiseOwl COBOL compiles — X3.23-1985 already carried both
      *> GR4's "the implementor shall specify the position and representation" and GR5 b)'s "the
      *> implementor defines what constitutes valid signs" — so the determination is edition-
      *> independent and the CLAIM to be edition-independent is what this file makes falsifiable.
      *> It brackets the supported range against conformance:cases/13.18.52-SIGN/pb803_sign_default_representation
      *> and conformance:cases/13.18.52-SIGN/pb803_sign_valid_set, which pin the same answers at the newest edition.
      *> No intrinsic function appears here: FUNCTION BYTE-LENGTH is a COBOL-2002 introduction, so
      *> the width claim rides entirely on the `|` sentinel, which needs no intrinsic to be
      *> refutable (a 4-character signed item would push it out of the window).
      *>
      *> THE DETERMINATION PINNED HERE (docs/CONFORMANCE.md DOC-A.1-177 / -178, default
      *> --sign-encoding=ibm): the sign fuses onto a DIGIT position — trailing when no SIGN clause
      *> applies — and 0-9 become "{ABCDEFGHI" positive / "}JKLMNOPQR" negative.  So -123 is `12L`,
      *> +123 is `12C`, SIGN IS LEADING -123 is `J23`, and the item is 3 character positions.
      *> The class legs read raw characters back through a REDEFINES window: `12C` and `12L` are
      *> valid signs, `12Z` is not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB803D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GN.
          05 GN-V   PIC S9(3) VALUE -123.
          05 GN-S   PIC X     VALUE "|".
       01 GP.
          05 GP-V   PIC S9(3) VALUE +123.
          05 GP-S   PIC X     VALUE "|".
       01 GL.
          05 GL-V   PIC S9(3) SIGN IS LEADING VALUE -123.
          05 GL-S   PIC X     VALUE "|".
       01 RAW.
          05 R3    PIC X(3).
          05 RT    REDEFINES R3 PIC S9(3) SIGN IS TRAILING.
       01 W4   PIC X(4).
       01 SHOW PIC -999.
       PROCEDURE DIVISION.
       MAIN.
           MOVE GN TO W4
           DISPLAY "NEG=[" W4 "]"
           MOVE GP TO W4
           DISPLAY "POS=[" W4 "]"
           MOVE GL TO W4
           DISPLAY "LEAD=[" W4 "]"
           MOVE "12C" TO R3
           PERFORM SHOW-T
           MOVE "12L" TO R3
           PERFORM SHOW-T
           MOVE "12Z" TO R3
           PERFORM SHOW-T
           EXIT PROGRAM.
       SHOW-T.
           IF RT IS NUMERIC
              MOVE RT TO SHOW
              DISPLAY "T[" R3 "]=Y " SHOW
           ELSE
              DISPLAY "T[" R3 "]=N"
           END-IF.
       END PROGRAM PB803D.
      *>--- test
      *> id: l1_sign_signed_item_conversion
      *> rules: [GR-13.18.52.4-7]
      *> accept: [85, 2002, 2014, 2023]
      *>---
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
       PROGRAM-ID. L1SGN02.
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
       END PROGRAM L1SGN02.
      *>--- test
      *> id: pb3229-sign-numeric-edited-category
      *> rules: [SR-13.18.52.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB3229 - ISO 13.18.52.3 SR1 (cite.py OK): the SIGN clause may
      *> be specified only for "a numeric data or screen description entry
      *> whose picture character-string contains the symbol 'S'". E is
      *> numeric-edited (PIC ZZ9, 8.5.2.1 Table 2), so the entry is refused,
      *> and the refusal names the category in Table 2's word, numeric-edited.
      *> It used to print the model's enum name, "category numericedited".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3229SG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC ZZ9 SIGN IS LEADING.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY E
           STOP RUN.
      *>--- test
      *> id: pb537_sign_clause_subjects
      *> rules: [SR-13.18.52.3-1]
      *> accept: [85]
      *>---
      *> ISO 13.18.52.3 SR1: "The SIGN clause may be specified only for: - a numeric data or screen description
      *> entry whose picture character-string contains the symbol 'S' - a numeric report group description
      *> entry whose picture character-string contains the symbol 'S' - an alphanumeric group item, national
      *> group item, or strongly-typed group item."  SR2: "The usage of an elementary item for which the SIGN
      *> clause is specified shall be display or national."  Every SIGN clause below is on a subject SR1 admits,
      *> with a usage SR2 admits - kb/Work PB537's screen must accept each one, including a group whose SIGN
      *> clause covers an ALPHANUMERIC subordinate (SR1 speaks of the entry that specifies the clause, and
      *> 13.18.52.4 GR1 applies it "for each numeric item subordinate to the group"), and a numeric report group
      *> description entry. A group whose USAGE clause makes a SIGNED subordinate binary is legal by the 2023 text
      *> (SR2 speaks of an ELEMENTARY item for which the clause is specified) but not by COBOL-85, whose SIGN rules
      *> require "the numeric data description entries to which the SIGN clause applies" to be USAGE DISPLAY
      *> (kb/Work PB1319; the derived 2002 edge, VCR row 7.40): that subject is the 2002 golden
      *> pb1319_sign_group_subjects_2002, and its 85 refusal is conformance:negative/pb1319-sign-group-comp-85.
      *>
      *> DERIVATION OF THE EXPECTED OUTPUT.  13.18.52.4 GR6 a)/b): with SEPARATE CHARACTER the sign occupies the
      *> leading (or trailing) character position, '+' for positive and '-' for negative.
      *>   A  PIC S9(3) SIGN LEADING SEPARATE VALUE -12     -> "-012"
      *>   G  (SIGN TRAILING SEPARATE) = GX "AB" + GN S9(2) -7 -> GX = "AB", GN = "07-"
      *>   B  PIC S9(2) SIGN TRAILING SEPARATE VALUE +5      -> "05+"
      *>   The report item COLUMN 1 PIC S9(3) SIGN LEADING SEPARATE SOURCE WN, WN = -5, is "-005" (13.18.53.4 GR1's
      *>   implicit MOVE into the printable item, then GR6); the report file is read back one character per record
      *>   (the pb482 precedent - LINE SEQUENTIAL is a COBOL-2023 introduction) keeping '-', '+' and digits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB537SGN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb537sgn.rpt".
           SELECT RDR ASSIGN TO "pb537sgn.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD PRT REPORT IS R-1.
       FD RDR.
       01 R-CHAR PIC X.
       WORKING-STORAGE SECTION.
       01 A  PIC S9(3) SIGN IS LEADING SEPARATE CHARACTER VALUE -12.
       01 G  SIGN IS TRAILING SEPARATE.
          05 GX PIC X(2) VALUE "AB".
          05 GN PIC S9(2) VALUE -7.
       01 B  PIC S9(2) SIGN TRAILING SEPARATE VALUE +5.
       01 WN PIC S9(3) VALUE -5.
       01 EOF-SW PIC 9 VALUE 0.
       01 NIMG PIC 99 VALUE 0.
       01 IMG PIC X(10) VALUE SPACES.
       01  A-E PIC +999.
       01  GN-E PIC 99+.
       01  B-E PIC 99+.
       REPORT SECTION.
       RD R-1 PAGE LIMIT IS 10 LINES.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC S9(3) SIGN IS LEADING SEPARATE SOURCE WN.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE A TO A-E
           DISPLAY "A=" A-E.
           MOVE GN TO GN-E
           DISPLAY "GX=" GX " GN=" GN-E.
           MOVE B TO B-E
           DISPLAY "B=" B-E.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           GENERATE DET-A.
           TERMINATE R-1.
           CLOSE PRT.
           OPEN INPUT RDR.
           PERFORM UNTIL EOF-SW = 1
               READ RDR
                   AT END MOVE 1 TO EOF-SW
                   NOT AT END
                       IF R-CHAR IS NUMERIC OR R-CHAR = "-"
                          OR R-CHAR = "+"
                           ADD 1 TO NIMG
                           MOVE R-CHAR TO IMG(NIMG:1)
                       END-IF
               END-READ
           END-PERFORM.
           CLOSE RDR.
           DISPLAY "IMG=" IMG.
           EXIT PROGRAM.
       END PROGRAM PB537SGN.
      *>--- test
      *> id: pb536_code_set_group_sign
      *> rules: [SR-13.18.52.3-3, GR-13.18.52.4-1, 1985-SR-VI.5.12.3-3]
      *> accept: [85]
      *>---
      *> kb/Work PB536 - the CODE-SET record screen vs a SIGN clause INHERITED from a containing group.
      *>
      *> ISO 13.18.13.3 SR3 a): "if alphabet-name-1 is specified, all elementary data items of all record
      *> description entries associated with the file shall be described as usage display, and any signed
      *> numeric data items shall be described with the SIGN IS SEPARATE clause". 13.18.52.3 SR3 states the
      *> same requirement from the SIGN clause's side.
      *>
      *> WHAT "DESCRIBED WITH" MEANS FOR A SUBORDINATE ITEM is 13.18.52.4 GR1: "The SIGN clause specifies the
      *> position and the mode of representation of the operational sign for the numeric item to which it
      *> applies, OR FOR EACH NUMERIC ITEM SUBORDINATE TO THE GROUP TO WHICH IT APPLIES." N is subordinate to
      *> G, G carries SIGN IS LEADING SEPARATE, and N's picture character-string contains 'S' (GR1 sentence 2),
      *> so the clause applies to N: this record IS described with the SIGN IS SEPARATE clause and the program
      *> SHALL COMPILE. The compiler used to refuse it with COBOL1672 because the screen ran at file-section
      *> bind time, one phase before the group-clause propagation - a rejection by an ordering, not by a rule.
      *>
      *> EVERY expected character below is computed from the rules, never read off a run:
      *>   13.18.52.4 GR6 a) - with SEPARATE CHARACTER "the operational sign is presumed to be the leading
      *>     (or, respectively, trailing) character position of the data item to which it applies; this
      *>     character position is not a digit position", and GR6 b) - "The operational signs for positive and
      *>     negative are the basic special characters '+' and '-', respectively". LEADING, so N is one sign
      *>     character followed by its four digit positions: 5 character positions.
      *>   14.9.25.4 GR5 / 14.6.8 - MOVE -12 TO a S9(4) receiver aligns on the decimal point and space-fills,
      *>     which for a numeric receiver is zero fill: the digit positions hold 0012. With the negative sign
      *>     of GR6 b) that is the five characters -0012.
      *>   The record R is those 5 positions followed by T's 2 - the 7 characters -0012ZZ - and 13.18.13.4 GR7
      *>     makes STANDARD-1's medium correspondence the identity on these characters, so the round trip
      *>     through the file is byte-exact and R reads back unchanged.
      *>
      *> The other direction - a signed numeric record item under a CODE-SET FD that is described with NO
      *> SIGN SEPARATE clause at all, neither its own nor an inherited one - is
      *> conformance:cases/13.18.52-SIGN/pb536-code-set-signed-without-separate (COBOL1672).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB536GS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL1 IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb536gs.dat"
           ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F CODE-SET IS AL1.
       01  R.
           05  G SIGN IS LEADING SEPARATE.
               10  N PIC S9(4).
           05  T PIC X(2).
       WORKING-STORAGE SECTION.
       01  DONE PIC X VALUE "N".
       01  N-E PIC +9999.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           OPEN OUTPUT F
           MOVE -12 TO N
           MOVE "ZZ" TO T
           WRITE R
           CLOSE F
           MOVE SPACE TO T
           OPEN INPUT F
           READ F AT END MOVE "Y" TO DONE END-READ
           MOVE N TO N-E
           DISPLAY "N=[" N-E "]"
           DISPLAY "R=[" R "]"
           DISPLAY "DONE=" DONE
           CLOSE F
           EXIT PROGRAM.
       END PROGRAM PB536GS.
