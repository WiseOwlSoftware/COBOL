*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb493_report_group_sign_inherited
*> rules: [GR-13.18.52.4-1, GR-13.18.52.4-2, GR-13.18.52.4-3]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB493 - a SIGN clause written on a REPORT GROUP description entry that is a group applies to each
      *> signed numeric printable item subordinate to it, exactly as a data division group's clause does.
      *> GR1: "The SIGN clause specifies the position and the mode of representation of the operational sign for the
      *>   numeric item to which it applies, or for each numeric item subordinate to the group to which it applies."
      *>   cite.py: OK  13.18.52.4 1)  (General rules)
      *> GR2: "... the SIGN clause specified in the subordinate group item takes precedence for that subordinate group
      *>   item."   cite.py: OK  13.18.52.4 2)  (General rules)
      *> GR3: "... the SIGN clause specified in that elementary entry takes precedence for that elementary entry."
      *>   cite.py: OK  13.18.52.4 3)  (General rules)
      *> GR6 b): "The operational signs for positive and negative are the basic special characters '+' and '-',
      *>   respectively."   cite.py: OK  13.18.52.4 6) b)  (General rules)
      *> SR1's third bullet admits the clause on "an alphanumeric group item, national group item, or strongly-typed
      *>   group item" (cite.py: OK  13.18.52.3 1)), and a report group entry with subordinate entries is one; 13.15.3
      *>   does not restrict the clause there.
      *> Every sign below is SEPARATE, so GR6 a) and b) fix the whole image and no implementor determination enters:
      *> WN = -5, WP = +7.
      *>   DA (SIGN LEADING SEPARATE on the level 1 entry, GR1):  col 1 "-005", col 6 "+007".
      *>   DB (SIGN TRAILING SEPARATE on level 1) / first LINE (SIGN LEADING SEPARATE, GR2 wins for that line):
      *>     col 1 "-005" (the line's clause), col 6 "005-" (its own TRAILING clause, GR3).
      *>   DB / second LINE (no clause, the level 1 clause reaches it): col 1 "005-"; col 6 PIC 9(3) has no 'S' and
      *>     GR1 says "The SIGN clause applies only to numeric items whose picture character-string contains the
      *>     symbol 'S'", so it prints "007".
      *> Before the fix the report walk handed the enclosing USAGE down and dropped the SIGN: DA printed "00N" and
      *> "00G" (the implementor's trailing over-punch default, GR4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB493RG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB493RG.TXT".
           SELECT CHK ASSIGN TO "PB493RG.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WN      PIC S9(3) VALUE -5.
       01  WP      PIC S9(3) VALUE +7.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-BYTE PIC X.
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 10 LINES.
       01  DA TYPE DE LINE PLUS 1 SIGN LEADING SEPARATE.
           02  COLUMN 1 PIC S9(3) SOURCE WN.
           02  COLUMN 6 PIC S9(3) SOURCE WP.
       01  DB TYPE DE SIGN TRAILING SEPARATE.
           02  LINE PLUS 1 SIGN LEADING SEPARATE.
               03  COLUMN 1 PIC S9(3) SOURCE WN.
               03  COLUMN 6 PIC S9(3) SOURCE WN SIGN TRAILING SEPARATE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC S9(3) SOURCE WN.
               03  COLUMN 6 PIC 9(3) SOURCE WP.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DA.
           GENERATE DB.
           TERMINATE R1.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE CHK-REC TO WS-BYTE
                       PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           GOBACK.
       TAKE-BYTE.
           EVALUATE TRUE
               WHEN WS-BYTE = X"0A"
                   PERFORM SHOW-LINE
               WHEN WS-BYTE = X"0C"
                   IF WS-I > 0
                       PERFORM SHOW-LINE
                   END-IF
                   MOVE 0 TO WS-LN
               WHEN WS-BYTE = X"0D"
                   CONTINUE
               WHEN OTHER
                   ADD 1 TO WS-I
                   MOVE WS-BYTE TO WS-LINE(WS-I:1)
           END-EVALUATE.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           IF WS-LINE NOT = SPACES
               DISPLAY "LINE " WS-LN " [" WS-LINE(1:10) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
END PROGRAM PB493RG.
*>--- test
*> id: l1_sign_elementary_overrides_group
*> rules: [GR-13.18.52.4-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:13.18.52.4 GR3 — the SIGN clause of an ELEMENTARY numeric item
      *> subordinate to a group that carries its own SIGN clause takes
      *> precedence FOR THAT ELEMENTARY ENTRY, while the group's clause still
      *> governs its siblings.
      *>
      *> THE RULE. §2023:13.18.52.4 GR3: "If a SIGN clause is specified in an
      *> elementary numeric item subordinate to a group item for which a SIGN
      *> clause is specified, the SIGN clause specified in that elementary
      *> entry takes precedence for that elementary entry."
      *> Its complement is GR1: "The SIGN clause specifies the position and
      *> the mode of representation of the operational sign for the numeric
      *> item to which it applies, OR FOR EACH NUMERIC ITEM SUBORDINATE TO THE
      *> GROUP to which it applies." So one group here has to produce TWO
      *> different sign layouts at once, and GR3 decides which entry gets
      *> which.
      *>
      *> WHY THIS GOLDEN USES THE SEPARATE CHARACTER FORM ONLY. §2023:13.18.52.4
      *> GR6 makes both halves of a SEPARATE sign SPEC-DEFINED, so nothing
      *> below depends on an implementor determination:
      *>   GR6 a) "The operational sign is presumed to be the leading (or,
      *>          respectively, trailing) character position of the data item
      *>          to which it applies; this character position is not a digit
      *>          position." -> S9(3) SEPARATE occupies 3 digit positions plus
      *>          ONE more character position = 4 character positions, and
      *>          USAGE DISPLAY is one byte per character position
      *>          (docs/CONFORMANCE.md DOC-A.1-209), so 4 bytes.
      *>   GR6 b) "The operational signs for positive and negative are the
      *>          basic special characters '+' and '-', respectively."
      *>          (The printed standard sets that second character as a
      *>          typographic en dash. The basic special character it names
      *>          is Table 1's "minus sign (hyphen)", §2023:8.1.3.1 — U+002D
      *>          HYPHEN-MINUS — which is what is expected below.)
      *> The unseparate (over-punch) form is deliberately NOT used: §2023:13.18.52.4
      *> GR4/GR5 b) hand its representation to the implementor and that
      *> determination has no docs/CONFORMANCE.md A.1 row yet, so pinning a
      *> character here would pin an undocumented choice.
      *>
      *> DERIVATION OF EVERY EXPECTED CHARACTER.
      *> GNEG carries SIGN IS LEADING SEPARATE at the 01 level.
      *>   GN-A writes its OWN clause, SIGN IS TRAILING SEPARATE. GR3 gives
      *>        that entry to the elementary clause: 3 digits then the sign.
      *>        VALUE -12 in PIC S9(3) is the digit string "012", and GR6 b)
      *>        makes the negative sign '-', so GN-A is [012-].
      *>   GN-B writes no SIGN clause of its own, so GR1 reaches it from the
      *>        group: LEADING SEPARATE, sign then 3 digits = [-012].
      *>   The group image is the concatenation, [012--012], 8 bytes.
      *> GPOS is the same shape at VALUE +12; GR6 b) makes the positive sign
      *>   '+', so [012+] then [+012] = [012++012].
      *>
      *> WHAT EACH LEG DISCRIMINATES — this is not a vacuous pair.
      *>   If the elementary clause were LOST to the group's (GR3 ignored),
      *>   both entries would read LEADING SEPARATE and NEG would be
      *>   [-012-012]. If the group's clause did NOT reach GN-B (GR1 ignored),
      *>   GN-B would fall to the no-clause form of GR4, which occupies 3
      *>   character positions rather than 4, and LEN would read 7 rather
      *>   than 8. Both misreadings change a printed line.
      *> LEN also pins the sizes GR6 a) forces: the group 8, each elementary
      *>   4 — a separate sign character position is NOT a digit position, so
      *>   S9(3) SEPARATE is 4 and not 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SGN01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GNEG SIGN IS LEADING SEPARATE.
          05 GN-A PIC S9(3) SIGN IS TRAILING SEPARATE VALUE -12.
          05 GN-B PIC S9(3) VALUE -12.
       01 GPOS SIGN IS LEADING SEPARATE.
          05 GP-A PIC S9(3) SIGN IS TRAILING SEPARATE VALUE +12.
          05 GP-B PIC S9(3) VALUE +12.
       01 XN PIC X(8).
       01 XP PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           MOVE GNEG TO XN
           MOVE GPOS TO XP
           DISPLAY "LEN=" FUNCTION BYTE-LENGTH(GNEG)
               " " FUNCTION BYTE-LENGTH(GN-A)
               " " FUNCTION BYTE-LENGTH(GN-B)
           DISPLAY "NEG=[" XN "]"
           DISPLAY "POS=[" XP "]"
           GOBACK.
END PROGRAM L1SGN01.
*>--- test
*> id: pb803_sign_default_representation
*> rules: [GR-13.18.52.4-4, DOC-A.1-177]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:13.18.52.4 GR4 — the operational sign of a signed numeric item whose PICTURE
      *> contains 'S' and to which NO SIGN clause applies (Annex A.1 item 177, §2023:8.5.1.5;
      *> kb/Work PB803, owner decision 2026-09-09).
      *>
      *> THE RULE. §2023:13.18.52.4 GR4: "A numeric item whose picture character-string contains the
      *> symbol 'S', and to which no SIGN clause applies, has an operational sign. Neither the
      *> representation nor the position of that operational sign is specified by the symbol 'S'.
      *> The implementor shall specify the position and representation of the operational sign.
      *> General rules 5 and 6 do not apply to such signed numeric items."  §2023:8.5.1.5 states the
      *> obligation from the other end: "This clause is optional; if it is not used, operational
      *> signs will be represented as defined by the implementor."
      *>
      *> THE DETERMINATION PINNED HERE (docs/CONFORMANCE.md DOC-A.1-177). The sign is fused onto
      *> the TRAILING digit position, and WHICH character the digit becomes is the compile option
      *> --sign-encoding, whose default `ibm` is in force for this program: positive 0-9 fuse to
      *> "{ABCDEFGHI" and negative 0-9 to "}JKLMNOPQR".  So -123 is `12L` (negative table position
      *> 3) and +123 is `12C` (positive table position 3), and the fused sign occupies an EXISTING
      *> digit position: the item is 3 character positions, never 4.  The ALTERNATIVE convention is
      *> pinned by conformance:wiseowl/cases/13.18.52-SIGN/pb803_sign_encoding_ascii, which compiles under
      *> `*> options: sign-encoding=ascii`.
      *>
      *> WHY EACH LEG CAN FAIL — expected values derived from the determination above, not observed.
      *> NEG / POS read the two table halves as RAW CHARACTERS through an alphanumeric GROUP move
      *>   (§2023:14.9.25.4 GR4: a group move transfers character positions "without consideration for
      *>   the individual elementary or group items contained within"), so what is displayed is the
      *>   STORAGE and not a re-rendering of the value.
      *> The `|` sentinel immediately after the signed item inside the same group is what makes the
      *>   WIDTH claim falsifiable: were the fused sign to take a character position of its own, the
      *>   sentinel would sit at position 5 and the 4-character window would show the digits shifted
      *>   with no `|` at all.  FUNCTION BYTE-LENGTH states the same two widths independently (3 for
      *>   the item, 4 for the group), so the leg fails if either reader alone drifts.
      *> TRAIL / LEAD are GR4's OTHER half, the POSITION, and they are the reference points that
      *>   make the claim refutable: an item that WRITES `SIGN IS TRAILING` must produce the SAME
      *>   image as the no-clause item (`12L`) and one that writes `SIGN IS LEADING` a DIFFERENT one
      *>   (`J23`).  A determination of LEADING would invert both comparisons.
      *> VNEG / VPOS close the round trip: the character that carried the sign carries it back, so
      *>   the representation and the algebraic value are pinned to agree rather than separately.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB803A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GN.
          05 GN-V   PIC S9(3) VALUE -123.
          05 GN-S   PIC X     VALUE "|".
       01 GP.
          05 GP-V   PIC S9(3) VALUE +123.
          05 GP-S   PIC X     VALUE "|".
       01 GT.
          05 GT-V   PIC S9(3) SIGN IS TRAILING VALUE -123.
       01 GL.
          05 GL-V   PIC S9(3) SIGN IS LEADING  VALUE -123.
       01 W4   PIC X(4).
       01 W3   PIC X(3).
       01 SHOW PIC -999.
       PROCEDURE DIVISION.
       MAIN.
           MOVE GN TO W4
           DISPLAY "NEG=[" W4 "]"
           MOVE GP TO W4
           DISPLAY "POS=[" W4 "]"
           DISPLAY "LEN=" FUNCTION BYTE-LENGTH(GN-V)
               " " FUNCTION BYTE-LENGTH(GN)
           MOVE GT TO W3
           DISPLAY "TRAIL=[" W3 "]"
           MOVE GL TO W3
           DISPLAY "LEAD=[" W3 "]"
           MOVE GN-V TO SHOW
           DISPLAY "VNEG=[" SHOW "]"
           MOVE GP-V TO SHOW
           DISPLAY "VPOS=[" SHOW "]"
           GOBACK.
END PROGRAM PB803A.
*>--- test
*> id: pb3683-report-sign-without-separate-85
*> rules: [GR-13.18.52.4-5]
*> portable: unverified
*>---
      *> kb/Work PB3683 - ANSI X3.23-1985 required the SEPARATE phrase in a report description entry's SIGN clause;
      *> ISO/IEC 1989:2002 Annex F.2 item 123 (post-ballot text v200112.txt line 44299): "SIGN clause in a report
      *> description entry. The SEPARATE phrase is no longer required in a report description entry and the SIGN clause
      *> may be specified at the group level." The elementary entry below writes SIGN LEADING without SEPARATE, so at
      *> --std 85 it is refused with COBOL0900 (construct report-sign-without-separate-2002, VCR row 7.40); the 2002
      *> positive is 13.18.52-SIGN/pb3683_report_sign_2002. The 2023 text (13.18.52.4 GR5, cite.py: OK 13.18.52.4 5))
      *> gives the clause without SEPARATE an implementor-defined representation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3683N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB3683N1.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WN      PIC S9(3) VALUE -5.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 10 LINES.
       01  DA TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC S9(3) SOURCE WN SIGN LEADING.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DA.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
*>--- test
*> id: pb803_sign_valid_set
*> rules: [GR-13.18.52.4-5, DOC-A.1-178]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:13.18.52.4 GR5 — a signed numeric item whose SIGN clause omits SEPARATE CHARACTER
      *> (Annex A.1 item 178; kb/Work PB803, owner decision 2026-09-09).
      *>
      *> THE RULE, both halves.  §2023:13.18.52.4 GR5: "If the SEPARATE CHARACTER phrase is not
      *> specified, then:  a) The operational sign is presumed to be associated with the leading
      *> (or, respectively, trailing) digit position of the data item to which it applies.
      *> b) The implementor defines what constitutes valid signs for data items."
      *> a) is NORMATIVE and carries no latitude: the sign is associated with a DIGIT position, so
      *> it adds no character position.  b) is the whole of A.1 item 178, and §2023:8.8.4.4.4 GR3n.1.a
      *> delegates the NUMERIC class condition to it: "the condition is true if the presence or
      *> absence of an operational sign in the content of the data item ... is in agreement with the
      *> data description ... and if the content, except for the operational sign, consists entirely
      *> of the characters 0, 1, 2, 3, ..., 9. Valid operational signs are defined in 13.18.52,
      *> SIGN clause."
      *>
      *> ⛔ GR5 AND GR6 ARE MUTUALLY EXCLUSIVE BY THEIR OWN ANTECEDENTS, so every leg below writes a
      *> SIGN clause WITHOUT SEPARATE.  A `SIGN IS TRAILING SEPARATE` leg would pin §2023:13.18.52.4 GR6,
      *> a different rule with no implementor latitude at all ("The operational signs for positive
      *> and negative are the basic special characters '+' and '-'").
      *>
      *> THE DETERMINATION PINNED HERE (docs/CONFORMANCE.md DOC-A.1-178), under the default
      *> --sign-encoding=ibm: the valid characters at the SIGN POSITION are the plain digits 0-9
      *> (an item whose sign was never punched), "{ABCDEFGHI" (+0..+9) and "}JKLMNOPQR" (-0..-9);
      *> every other character position must be a plain digit.  Any other character at the sign
      *> position makes the item NOT NUMERIC.
      *>
      *> WHY EACH LEG CAN FAIL — expected values derived from the determination, not observed.
      *> WIDTH is GR5 a): a LEADING item and a TRAILING item are each 3 character positions on
      *>   PIC S9(3), and the enclosing group of 3 + 1 + 3 + 1 is 8.  An implementation that gave a
      *>   fused sign a character position of its own answers 4 4 10 here.
      *> The class legs load RAW CHARACTERS into a PIC X(3) and read them through a REDEFINES
      *>   window, so nothing the compiler stored can mask what the class condition accepts.  The
      *>   accepted set is exercised at BOTH ends of each table (the position-0 characters `{` and
      *>   `}`, which are the ones a "letters only" reading would drop) and the REFUSED set contains
      *>   the four near-misses that a sloppy predicate lets through: the SEPARATE signs `+`/`-`
      *>   (GR6's characters, not GR5's), a space, the LOWER-CASE `l` (the table is upper-case), and
      *>   `Z` (a letter just past the end of the `}J-R` run).
      *> Every ACCEPTED leg also prints the algebraic value, so the class test and the value are
      *>   pinned to agree: `12{` is +120 and `12}` is -120 -- table position 0 is the digit 0, not
      *>   a sign-only character.  A REFUSED leg prints no value: what a numeric operation makes of
      *>   incompatible content is §2023:14.6.13.2's question, not this rule's, and pinning it here would
      *>   file one determination under another's number.
      *> The L legs repeat the set at the LEADING position, which is GR5 a)'s "or, respectively":
      *>   the same table, read at the other end of the item.  ⛔ THEIR VALUES ARE 323 / -323 / 023,
      *>   NOT 123 / -123 / 023, and that is the point: a punched character carries a DIGIT as well
      *>   as a sign, so `C` at the LEADING position contributes the digit 3 (positive table position
      *>   3) exactly as it contributes the digit 3 at the trailing position of `12C`.  An
      *>   implementation that treated the punch as a sign-only marker and left the underlying digit
      *>   alone would answer 123 / -123 here and pass every other leg in this file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB803B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GW.
          05 GWL   PIC S9(3) SIGN IS LEADING.
          05 GWM   PIC X VALUE "|".
          05 GWT   PIC S9(3) SIGN IS TRAILING.
          05 GWE   PIC X VALUE "|".
       01 RAW.
          05 R3    PIC X(3).
          05 RT    REDEFINES R3 PIC S9(3) SIGN IS TRAILING.
          05 RL    REDEFINES R3 PIC S9(3) SIGN IS LEADING.
       01 SHOW PIC -999.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "WIDTH=" FUNCTION BYTE-LENGTH(GWL)
               " " FUNCTION BYTE-LENGTH(GWT)
               " " FUNCTION BYTE-LENGTH(GW)
           MOVE "123" TO R3
           PERFORM SHOW-T
           MOVE "12C" TO R3
           PERFORM SHOW-T
           MOVE "12L" TO R3
           PERFORM SHOW-T
           MOVE "12{" TO R3
           PERFORM SHOW-T
           MOVE "12}" TO R3
           PERFORM SHOW-T
           MOVE "12-" TO R3
           PERFORM SHOW-T
           MOVE "12+" TO R3
           PERFORM SHOW-T
           MOVE "12 " TO R3
           PERFORM SHOW-T
           MOVE "12l" TO R3
           PERFORM SHOW-T
           MOVE "12Z" TO R3
           PERFORM SHOW-T
           MOVE "C23" TO R3
           PERFORM SHOW-L
           MOVE "L23" TO R3
           PERFORM SHOW-L
           MOVE "{23" TO R3
           PERFORM SHOW-L
           MOVE "Z23" TO R3
           PERFORM SHOW-L
           GOBACK.
       SHOW-T.
           IF RT IS NUMERIC
              MOVE RT TO SHOW
              DISPLAY "T[" R3 "]=Y " SHOW
           ELSE
              DISPLAY "T[" R3 "]=N"
           END-IF.
       SHOW-L.
           IF RL IS NUMERIC
              MOVE RL TO SHOW
              DISPLAY "L[" R3 "]=Y " SHOW
           ELSE
              DISPLAY "L[" R3 "]=N"
           END-IF.
END PROGRAM PB803B.
*>--- test
*> id: pb188_table_value_image_width
*> rules: [GR-13.18.52.4-6, GR-13.18.63.4-12, GR-13.18.63.4-13]
*> accept: [2023]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB188TVW.
      *> kb/Work PB188 — THE WIDTH OF A FORMAT 2 (TABLE) VALUE SEEDED INTO A CHARACTER-IMAGE NUMERIC LEAF.
      *> PB188 landed the fix reasoning that its arm was DEAD: DataBinder.ValidateValueCategory meets a quoted
      *> literal on a numeric subject first (COBOL1657) and either errors or rewrites the raw text to the
      *> number, so item.RawValue no longer starts with a quote by the time either seeder sees it.  That was
      *> true of the FORMAT 1 input only.  ValueInitializer.InitializerFor's effRaw is
      *> `item.ValueAt(subs)`, whose Format-2 arm is fed per occurrence by the binder's TableValuePlan from
      *> DataBinder.BuildTableValueSpecs, which at the time called no screen at all - so the arm was LIVE
      *> through the format 2 (table) VALUE, and this program is the shape that measured it.
      *>
      *> MEASURED on 99bc08c8:  L1=[AA012012CC]  — ten characters where the group area is twelve.  The old
      *> spelling stored `StrStore(chars, pic.Length)`, the PICTURE's DIGIT COUNT (3), into a window whose
      *> width is the item's ImageWidth (4), so every following member of the group image was displaced.
      *> 13.18.52.4 GR6a is why the two numbers differ here: with SEPARATE CHARACTER "the operational sign is
      *> presumed to be the leading (or, respectively, trailing) character position of the data item ...; this
      *> character position is not a digit position", so PIC S9(3) SIGN SEPARATE occupies four positions and
      *> three digits.  Routing through NumFormatImage takes the width from the item's own pinned byte form.
      *>
      *> ⚠ THE LITERALS ARE NUMERIC, and they became numeric when kb/Work PB208 landed.  13.18.63.3 SR2 is an
      *> ALL FORMATS rule - "If the category of the subject of the entry is numeric, all literals in the VALUE
      *> clause shall be numeric" - so the quoted `VALUE "012"` this fixture used to write is a violation in
      *> format 2 exactly as in format 1, and it was accepted only because the format-2 screen did not exist.
      *> It exists now (DataBinder.ScreenValueLiteral, one funnel for every format), so the quoted spelling is
      *> COBOL1657 at strict and the numeric store under --permissive - the negative twin is
      *> conformance-suite/cases/13.18.63-VALUE/pb208-table-value-alphanumeric-on-numeric.cob.  THE WIDTH PIN IS
      *> UNCHANGED BY THAT: PB188's whole point was that the CCVS-leniency arm and the numeric arm are ONE
      *> encode (an alphanumeric literal on a numeric item is read AS the numeric literal SR2 asked for), so a
      *> numeric literal reaches the SAME RuntimeApi.NumFormatImage with the SAME item profile, and every
      *> expected value below is byte-for-byte what the quoted spelling produced under --permissive.
      *>
      *> EXPECTED VALUES ARE DERIVED FROM THE SPEC, not from the run:
      *>   13.18.63.4 GR12/GR13 - the FROM (1) TO (2) phrase initializes occurrence 1 to the literal and
      *>     reuses the (single) literal for occurrence 2.  GR11 carries GR5 and GR7 into format 2.
      *>   13.18.52.4 GR6b - the operational signs for positive and negative are '+' and '-'; both values are
      *>     positive, so the sign character is '+'.
      *>   13.18.52.4 GR6a - LEADING SEPARATE puts it in the leading character position and TRAILING SEPARATE
      *>     in the trailing one, over three zero-filled digit positions: LB = "+012", TB = "045+".
      *>   13.18.63.4 GR5/GR7 - the group area is the members' positions in order:
      *>     GL = "AA" + "+012" + "+012" + "CC";  GT = "AA" + "045+" + "045+" + "CC".
      *> The TRAILING twin is here because the LEADING one alone cannot tell a four-wide window from a
      *> three-wide one followed by a stray '+': it puts the extra position at the OTHER end.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GL.
          05 LA PIC X(2) VALUE "AA".
          05 LB PIC S9(3) SIGN IS LEADING SEPARATE OCCURS 2
             VALUE 12 FROM (1) TO (2).
          05 LC PIC X(2) VALUE "CC".
       01 GT.
          05 TA PIC X(2) VALUE "AA".
          05 TB PIC S9(3) SIGN IS TRAILING SEPARATE OCCURS 2
             VALUE 45 FROM (1) TO (2).
          05 TC PIC X(2) VALUE "CC".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "L1=[" GL "]"
           DISPLAY "L2=[" LB(1) "][" LB(2) "][" LC "]"
           DISPLAY "T1=[" GT "]"
           DISPLAY "T2=[" TB(1) "][" TB(2) "][" TC "]"
           GOBACK.
END PROGRAM PB188TVW.
*>--- test
*> id: pb1319-sign-group-unsigned-85
*> rules: [SR-13.18.52.3-1]
*> portable: unverified
*>---
      *> kb/Work PB1319 - COBOL-85 admits a group SIGN clause only on "a group item containing at least one such
      *> numeric data description entry" (one "whose PICTURE contains the character S"; ANSI X3.23-1985 as the vendor
      *> manuals transcribe it). G holds an alphanumeric and an UNSIGNED numeric item, so at --std 85 the clause is
      *> refused with COBOL0900. The 2023 text of 13.18.52.3 SR1 admits any alphanumeric group item
      *> (cite.py: OK  13.18.52.3 1)), and the derived edge is 2002 (VCR row 7.40); the positive is
      *> 2002/pb1319_sign_group_subjects_2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1319U.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G SIGN IS LEADING SEPARATE.
          05 X PIC X(3) VALUE "ABC".
          05 N PIC 9(3) VALUE 5.
       PROCEDURE DIVISION.
           DISPLAY G
           STOP RUN.
*>--- test
*> id: pb3683-report-group-sign-85
*> rules: [SR-13.18.52.3-1]
*> portable: unverified
*>---
      *> kb/Work PB3683 - ANSI X3.23-1985 admitted the SIGN clause in a report description entry on an elementary
      *> entry only; ISO/IEC 1989:2002 Annex F.2 item 123 (post-ballot text v200112.txt line 44299): "... the SIGN
      *> clause may be specified at the group level." DA below is a GROUP (it has a subordinate entry) that writes
      *> SIGN LEADING SEPARATE, so at --std 85 it is refused with COBOL0900 (construct report-group-sign-2002, VCR row
      *> 7.40); SEPARATE is written, so only the group half of the rule applies. The 2002 positive is
      *> 13.18.52-SIGN/pb493_report_group_sign_inherited (SEPARATE) and 13.18.52-SIGN/pb3683_report_sign_2002. The 2023
      *> text, 13.18.52.3 SR1 (cite.py: OK 13.18.52.3 1)), admits "an alphanumeric group item, national group item, or
      *> strongly-typed group item".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3683N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB3683N2.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WN      PIC S9(3) VALUE -5.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 10 LINES.
       01  DA TYPE DE LINE PLUS 1 SIGN LEADING SEPARATE.
           02  COLUMN 1 PIC S9(3) SOURCE WN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DA.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
*>--- test
*> id: pb3683_report_sign_2002
*> rules: [SR-13.18.52.3-1, GR-13.18.52.4-5]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB3683 - a SIGN clause in a REPORT GROUP description entry that COBOL-85 refused: one written WITHOUT
      *> the SEPARATE CHARACTER phrase, and one written on a report group entry that is a GROUP. ISO/IEC 1989:2002
      *> Annex F.2 item 123 introduces both: "SIGN clause in a report description entry. The SEPARATE phrase is no
      *> longer required in a report description entry and the SIGN clause may be specified at the group level."
      *> (post-ballot text v200112.txt line 44299; cite.py checks only the 2023 text). The 85 refusals are
      *> conformance:negative/pb3683-report-sign-without-separate-85 and conformance:negative/pb3683-report-group-sign-85.
      *> SR1: "The SIGN clause may be specified only for: ... a numeric report group description entry whose picture
      *>   character-string contains the symbol 'S' ... an alphanumeric group item, national group item, or
      *>   strongly-typed group item."   cite.py: OK  13.18.52.3 1)  (Syntax rules)
      *> GR5: "If the SEPARATE CHARACTER phrase is not specified, then:" the operational sign is fused onto the leading
      *>   (or trailing) digit position and the implementor defines the valid signs.   cite.py: OK  13.18.52.4 5)
      *>   (General rules); the representation is the implementor's, pinned by docs/CONFORMANCE.md DOC-A.1-177
      *>   (--sign-encoding ibm, the default): positive 0-9 fuse to "{ABCDEFGHI" and negative 0-9 to "}JKLMNOPQR", on the
      *>   LEADING digit for SIGN LEADING and the TRAILING digit for SIGN TRAILING.
      *> WN = -5 (digits 005), WP = +7 (digits 007):
      *>   DA - elementary entries, SIGN written without SEPARATE: col 1 SIGN LEADING, -5 -> "}05" (0 fuses to "}");
      *>        col 6 SIGN TRAILING, +7 -> "00G" (7 fuses to "G").
      *>   DB - SIGN TRAILING on the level 1 entry, a GROUP (SR1's group bullet), no SEPARATE; GR1 hands it to each
      *>        signed numeric item below: col 1 -5 -> "00N" (5 fuses to "N"), col 6 +7 -> "00G".
      *> The SEPARATE group case is conformance:cases/13.18.52-SIGN/pb493_report_group_sign_inherited.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3683RS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB3683RS.TXT".
           SELECT CHK ASSIGN TO "PB3683RS.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WN      PIC S9(3) VALUE -5.
       01  WP      PIC S9(3) VALUE +7.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-BYTE PIC X.
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 10 LINES.
       01  DA TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC S9(3) SOURCE WN SIGN LEADING.
           02  COLUMN 6 PIC S9(3) SOURCE WP SIGN TRAILING.
       01  DB TYPE DE LINE PLUS 1 SIGN TRAILING.
           02  COLUMN 1 PIC S9(3) SOURCE WN.
           02  COLUMN 6 PIC S9(3) SOURCE WP.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DA.
           GENERATE DB.
           TERMINATE R1.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE CHK-REC TO WS-BYTE
                       PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           GOBACK.
       TAKE-BYTE.
           EVALUATE TRUE
               WHEN WS-BYTE = X"0A"
                   PERFORM SHOW-LINE
               WHEN WS-BYTE = X"0C"
                   IF WS-I > 0
                       PERFORM SHOW-LINE
                   END-IF
                   MOVE 0 TO WS-LN
               WHEN WS-BYTE = X"0D"
                   CONTINUE
               WHEN OTHER
                   ADD 1 TO WS-I
                   MOVE WS-BYTE TO WS-LINE(WS-I:1)
           END-EVALUATE.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           IF WS-LINE NOT = SPACES
               DISPLAY "LINE " WS-LN " [" WS-LINE(1:10) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
END PROGRAM PB3683RS.
*>--- test
*> id: pb537-sign-clause-subject
*> rules: [SR-13.18.52.3-1, SR-13.18.52.3-2]
*> portable: unverified
*>---
      *> ISO 13.18.52.3 SR1: "The SIGN clause may be specified only for: - a numeric data or screen description
      *> entry whose picture character-string contains the symbol 'S' - a numeric report group description
      *> entry whose picture character-string contains the symbol 'S' - an alphanumeric group item, national
      *> group item, or strongly-typed group item."  SR2: "The usage of an elementary item for which the SIGN
      *> clause is specified shall be display or national."  Each entry below violates one of the two, and
      *> each compiled clean at every edition before kb/Work PB537 - COBOL2422:
      *>   U  - numeric, no 'S' (SR1)          X  - alphanumeric ELEMENTARY item (SR1; only a GROUP is admitted)
      *>   E  - numeric-edited, no 'S' (SR1)   C  - S9(4) COMP (SR2)       P - S9(4) COMP-3 (SR2)
      *>   I  - USAGE INDEX, no PICTURE (SR1)  GC - inherits COMP from its group (SR2 reads the usage it HAS)
      *>   the report entry - numeric, no 'S' (SR1's report bullet).
      *> The positive twin is conformance/85/pb537_sign_clause_subjects.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB537NSG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb537nsg.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 U  PIC 9(3) SIGN IS LEADING.
       01 X  PIC X(3) SIGN IS LEADING.
       01 E  PIC ZZ9 SIGN IS LEADING.
       01 C  PIC S9(4) USAGE COMP SIGN IS LEADING SEPARATE.
       01 P  PIC S9(4) USAGE COMP-3 SIGN IS TRAILING.
       01 I  USAGE INDEX SIGN IS LEADING.
       01 G  USAGE COMP.
          05 GC PIC S9(4) SIGN IS LEADING.
       01 WN PIC S9(3) VALUE -5.
       REPORT SECTION.
       RD R-1 PAGE LIMIT IS 30 LINES.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 9(3) SIGN IS LEADING SEPARATE SOURCE WN.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-A.
           TERMINATE R-1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1319_sign_group_subjects_2002
*> rules: [SR-13.18.52.3-1, SR-13.18.52.3-2, GR-13.18.52.4-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1319 - the two group SIGN subjects COBOL-85 refused and the 2023 text admits (the derived 2002 edge,
      *> VCR row 7.40; the 85 refusals are conformance:negative/pb1319-sign-group-unsigned-85 and
      *> conformance:negative/pb1319-sign-group-comp-85).
      *> SR1: "The SIGN clause may be specified only for: ... an alphanumeric group item, national group item, or
      *>   strongly-typed group item."   cite.py: OK  13.18.52.3 1)  (Syntax rules)
      *> SR2: "The usage of an elementary item for which the SIGN clause is specified shall be display or national."
      *>   cite.py: OK  13.18.52.3 2)  (Syntax rules)
      *> GR1: "The SIGN clause applies only to numeric items whose picture character-string contains the symbol 'S'."
      *>   cite.py: OK  13.18.52.4 1)  (General rules)
      *> G1 (SIGN LEADING SEPARATE) holds no signed numeric item - legal by SR1 - so the clause applies to nothing:
      *>   X1 "ABC", N1 PIC 9(3) 5 -> "005" (GR1: no 'S', no sign position).
      *> G2 (SIGN LEADING SEPARATE) holds a binary signed item C2 and a display signed item D2: SR2 speaks of the entry
      *>   that WRITES the clause, so both are legal; D2 = -8 -> "-008" (GR6 a/b); C2 keeps its binary form
      *>   (CONFORMANCE.md D-SIGN1), so its byte length is 2 and DISPLAY shows its value "-007" through the display
      *>   conversion of a signed binary item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1319G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1 SIGN IS LEADING SEPARATE.
          05 X1 PIC X(3) VALUE "ABC".
          05 N1 PIC 9(3) VALUE 5.
       01 G2 SIGN IS LEADING SEPARATE.
          05 C2 PIC S9(3) COMP VALUE -7.
          05 D2 PIC S9(3) VALUE -8.
       PROCEDURE DIVISION.
           DISPLAY "G1=" G1
           DISPLAY "D2=" D2 " LEN-D2=" FUNCTION LENGTH(D2)
           DISPLAY "C2=" C2 " BYTES-C2=" FUNCTION BYTE-LENGTH(C2)
           GOBACK.
END PROGRAM PB1319G.
*>--- test
*> id: pb1319-sign-group-comp-85
*> rules: [SR-13.18.52.3-2]
*> portable: unverified
*>---
      *> kb/Work PB1319 - COBOL-85 requires "The numeric data description entries to which the SIGN clause applies"
      *> to be "described ... as USAGE IS DISPLAY" (ANSI X3.23-1985 as the vendor manuals transcribe it). H's USAGE
      *> COMP makes its signed subordinate GB binary, and the group's SIGN clause applies to GB, so at --std 85 the
      *> clause is refused with COBOL0900. The 2023 text of 13.18.52.3 SR2 speaks only of "an elementary item for
      *> which the SIGN clause is specified" (cite.py: OK  13.18.52.3 2)), and the derived edge is 2002 (VCR row
      *> 7.40); the positive is 2002/pb1319_sign_group_subjects_2002. This subject stood as row H of the 85 golden
      *> pb537_sign_clause_subjects until PB1319.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1319C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 H USAGE COMP SIGN IS LEADING.
          05 GB PIC S9(4) VALUE -3.
       PROCEDURE DIVISION.
           DISPLAY GB
           STOP RUN.
