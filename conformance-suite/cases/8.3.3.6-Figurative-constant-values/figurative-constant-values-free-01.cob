*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1414_inspect_low_value_follows_program_collating_sequence
*> rules: [GR-8.3.3.6.4-7]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB1414 - ISO 8.3.3.6.4 GR7: at run time LOW-VALUE is the character with the lowest
      *>   ordinal position in the runtime collating sequence. PROGRAM COLLATING SEQUENCE AL
      *>   orders "B" first, so INSPECT sees LOW-VALUE as "B" (was the native U+0000).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1414P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X.
       OBJECT-COMPUTER. X
           PROGRAM COLLATING SEQUENCE IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS "B" "A" "C".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T   PIC X(5) VALUE "ABBCB".
       01  N   PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           INSPECT T TALLYING N FOR ALL LOW-VALUE
           DISPLAY N
           INSPECT T REPLACING ALL LOW-VALUE BY "Z"
           DISPLAY T
           GOBACK.
END PROGRAM PB1414P.
*>--- test
*> id: da1_alphabet_hex_thru
*> rules: [GR-8.3.3.6.4-7, GR-12.3.7.4-7, GR-12.3.7.4-9]
*> accept: [2002]
*> portable: unverified
*>---
      *> DA1 (CONFORMANCE-FIX-QUEUE, discovered during CA3): a HEXADECIMAL-format literal (X"hh", ISO §2023:8.3.3.2 — each
      *> hex-digit pair is one character) in an ALPHABET clause is decoded to its character value, so a THRU range over
      *> hex literals assigns positions per §2023:12.3.7.4 GR5. ALPHABET AL IS X"5A" THRU X"41" is the DESCENDING native run
      *> Z(X"5A")..A(X"41"), assigned ascending positions 1..26 — so LOW-VALUE (lowest position) = 'Z' (§2023:8.3.3.6.4 GR7)
      *> and 'A' (position 26) collates ABOVE 'Z' (position 1) (§2023:8.8.4.2.7). Pre-fix a hex literal fell through to raw
      *> text, its length != 1 skipped the THRU range, and the alphabet was silently left NATIVE (LOW-VALUE = X"00",
      *> 'A' < 'Z') — the DA1 defect. A char-literal THRU ("Z" THRU "A") always worked; only hex decode was missing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DA1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. XX PROGRAM COLLATING SEQUENCE AL.
       SPECIAL-NAMES. ALPHABET AL IS X"5A" THRU X"41".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X.
       PROCEDURE DIVISION.
       MAIN.
           MOVE LOW-VALUE TO WS-X
           DISPLAY "LOW=" WS-X
           IF "A" > "Z" DISPLAY "A-GT-Z" ELSE DISPLAY "Z-GT-A" END-IF
           GOBACK.
END PROGRAM DA1.
*>--- test
*> id: pb1414_figurative_follows_program_collating_sequence_every_verb
*> rules: [GR-8.3.3.6.4-7, SR-14.9.22.3-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB1414 sweep - ISO 8.3.3.6.4 GR7: "At runtime, when referenced outside the SPECIAL-NAMES paragraph, the
      *>   low-value format represents the character, or multiple-character combination, that has the lowest
      *>   ordinal position in the runtime collating sequence."  (cite.py --check 8.3.3.6.4 -> OK 7)
      *> GR1: "When a figurative constant is used in a context requiring national characters, the figurative
      *>   constant represents a national character value."  (cite.py --check 8.3.3.6.4 -> OK 1)
      *> The alphanumeric program collating sequence AL orders "B" first, the NATIONAL one (NAL) orders "C"
      *> first, so every verb that reads LOW-VALUE must answer "B" for an alphanumeric context and "C" for a
      *> national one - never the native U+0000 and never the other class's answer. The two alphabets differ on
      *> purpose: a national context that took the alphanumeric sequence (or the reverse) is a visible failure.
      *> WHY EACH LEG CAN FAIL:
      *>  MX/MN/MNG/MAG/MXE/MREF - the MOVE receivers: elementary alphanumeric, elementary national, a
      *>      GROUP-USAGE NATIONAL group (national by GR1), an alphanumeric group, an alphanumeric-edited item
      *>      (BB B: the B insertion character is a space) and a reference-modified slice.
      *>  INT   - INITIALIZE ... REPLACING ALPHANUMERIC BY LOW-VALUE NATIONAL BY LOW-VALUE.
      *>  STR/STRN/UNS - STRING (both classes) and UNSTRING DELIMITED BY LOW-VALUE (kb/Work PB1185).
      *>  CMP/SRCH/EV/88 - relation, SEARCH WHEN, EVALUATE WHEN and a level-88 VALUE LOW-VALUE.
      *>  IBEF/IBEFN/IAFTN/ICONV/ICONVN/IREP/IREPN/GBEF/GALL - INSPECT BEFORE/AFTER/CONVERTING/REPLACING and a
      *>      TALLYING operand, over alphanumeric identifier-1, national identifier-1 and a GROUP-USAGE NATIONAL
      *>      identifier-1 (the group has no PICTURE, so its class - national - must decide, kb/Work PB1414).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1414SWP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X
           PROGRAM COLLATING SEQUENCE FOR ALPHANUMERIC IS AL
                                      FOR NATIONAL IS NAL.
       SPECIAL-NAMES.
           ALPHABET AL IS "B" "A" "C"
           ALPHABET NAL FOR NATIONAL IS N"CAB".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XA PIC X(3).
       01 XI PIC X(5).
       01 NA PIC N(3).
       01 NI PIC N(5).
       01 NG GROUP-USAGE NATIONAL.
          05 NGA PIC N(5).
       01 AG.
          05 AGA PIC X(3).
       01 XE PIC XXBX.
       01 XR PIC X(6) VALUE "AAAAAA".
       01 TBL.
          05 TE OCCURS 3 INDEXED BY IX PIC X.
          05 TN OCCURS 3 PIC N.
       01 I PIC 9.
       01 R PIC X(10).
       01 RN PIC N(10).
       01 PTR PIC 99.
       01 N PIC 99.
       01 W PIC X VALUE "B".
          88 ISLOW VALUE LOW-VALUE.
       PROCEDURE DIVISION.
           MOVE LOW-VALUE TO XA. DISPLAY "MX=" XA.
           MOVE LOW-VALUE TO NA. DISPLAY "MN=" NA.
           MOVE LOW-VALUE TO NG. DISPLAY "MNG=" NG.
           MOVE LOW-VALUE TO AG. DISPLAY "MAG=" AG.
           MOVE LOW-VALUE TO XE. DISPLAY "MXE=" XE.
           MOVE LOW-VALUE TO XR(2:3). DISPLAY "MREF=" XR.
           INITIALIZE TBL REPLACING ALPHANUMERIC BY LOW-VALUE
                                     NATIONAL BY LOW-VALUE.
           DISPLAY "INT=" TE(1) TE(2) "/" TN(1) TN(2).
           MOVE SPACES TO R.
           STRING LOW-VALUE DELIMITED SIZE INTO R.
           DISPLAY "STR=" R.
           MOVE SPACES TO RN.
           STRING LOW-VALUE DELIMITED SIZE INTO RN.
           DISPLAY "STRN=" RN.
           MOVE "ABCBA" TO R.
           MOVE 1 TO PTR.
           UNSTRING R DELIMITED BY LOW-VALUE INTO XA WITH POINTER PTR.
           DISPLAY "UNS=" XA "/" PTR.
           MOVE "BAC" TO XA.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
              IF XA(I:1) = LOW-VALUE DISPLAY "CMP" I END-IF
           END-PERFORM.
           SET IX TO 1.
           SEARCH TE
              WHEN TE(IX) = LOW-VALUE DISPLAY "SRCH"
           END-SEARCH.
           EVALUATE XA(1:1) WHEN LOW-VALUE DISPLAY "EV-Y"
              WHEN OTHER DISPLAY "EV-N" END-EVALUATE.
           IF ISLOW DISPLAY "88Y" ELSE DISPLAY "88N" END-IF.
           DISPLAY "DSP=" LOW-VALUE "=".
           MOVE "AZBZA" TO XI.
           MOVE N"AZCZA" TO NI.
           MOVE N"AZCZA" TO NGA.
           MOVE 0 TO N.
           INSPECT XI TALLYING N FOR ALL "Z" BEFORE LOW-VALUE.
           DISPLAY "IBEF=" N.
           MOVE 0 TO N.
           INSPECT NI TALLYING N FOR ALL N"Z" BEFORE LOW-VALUE.
           DISPLAY "IBEFN=" N.
           MOVE 0 TO N.
           INSPECT NI TALLYING N FOR ALL N"Z" AFTER LOW-VALUE.
           DISPLAY "IAFTN=" N.
           MOVE 0 TO N.
           INSPECT NG TALLYING N FOR ALL N"Z" BEFORE LOW-VALUE.
           DISPLAY "GBEF=" N.
           MOVE 0 TO N.
           INSPECT NG TALLYING N FOR ALL LOW-VALUE.
           DISPLAY "GALL=" N.
           INSPECT XI CONVERTING "Z" TO LOW-VALUE.
           DISPLAY "ICONV=" XI.
           INSPECT NI CONVERTING N"Z" TO LOW-VALUE.
           DISPLAY "ICONVN=" NI.
           MOVE "AZBZA" TO XI.
           INSPECT XI REPLACING ALL "Z" BY LOW-VALUE.
           DISPLAY "IREP=" XI.
           MOVE N"AZCZA" TO NI.
           INSPECT NI REPLACING ALL N"Z" BY LOW-VALUE.
           DISPLAY "IREPN=" NI.
           GOBACK.
END PROGRAM PB1414SWP.
*>--- test
*> id: pb1415-value-all-zero-numeric
*> rules: [SR-8.3.3.6.3-1]
*> portable: unverified
*>---
      *> ALL ZERO IN THE VALUE CLAUSE OF A NUMERIC ITEM (kb/Work PB1415).
      *> ISO/IEC 1989:2023 §2023:8.3.3.6.3 SR1a: "If the literal is restricted to a numeric
      *> literal, the only figurative constant permitted is ZERO (ZEROS, ZEROES) without
      *> the ALL phrase." §2023:13.18.63.3 SR2 restricts the VALUE literals of a numeric
      *> subject to numeric ones, so V6's VALUE and C4's level-88 VALUE are both barred.
      *> Edge DERIVED at 2002 (VCR Table 7 row 7.28): accepted at 85, where the 85
      *> twin is conformance/85/pb1415_all_zero_numeric_85. Refused, COBOL0902.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1415VZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V6 PIC 9(3) VALUE ALL ZEROES.
       01 V4 PIC 9.
          88 C4 VALUE ALL ZERO.
       PROCEDURE DIVISION.
           DISPLAY V6
           STOP RUN.
*>--- test
*> id: pb1544-call-by-value-symbolic-character
*> rules: [SR-8.3.3.6.3-1]
*> portable: unverified
*>---
*> ISO 14.9.4.3 SR23 - "If literal-2 or its corresponding formal parameter is specified with the BY VALUE phrase,
*> literal-2 shall be a numeric literal." A symbolic-character is literal-2 - it "defines a figurative constant"
*> (12.3.7.4 GR11 a)) - and a figurative constant other than ZERO is never numeric (8.3.3.6.3 SR1 a)), so BY VALUE SA
*> is refused BY NAME, COBOL1762 (kb/Work PB1544: it was "not defined").
IDENTIFICATION DIVISION.
PROGRAM-ID. NEG1544A.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    SYMBOLIC CHARACTERS SA IS 66.
PROCEDURE DIVISION.
MAIN.
    CALL "NEG1544S" AS NESTED USING BY VALUE SA.
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEG1544S.
DATA DIVISION.
LINKAGE SECTION.
01 LV PIC 9(4).
PROCEDURE DIVISION USING BY VALUE LV.
P.
    GOBACK.
END PROGRAM NEG1544S.
END PROGRAM NEG1544A.
*>--- test
*> id: pb1544-invoke-by-value-symbolic-character
*> rules: [SR-8.3.3.6.3-1]
*> portable: unverified
*>---
      *> kb/Work PB1544 -- ISO 14.9.23.3 SR16: "If literal-2 or its corresponding formal parameter is
      *> specified with the BY VALUE phrase, literal-2 shall be a numeric literal." A symbolic-character
      *> is literal-2 - it "defines a figurative constant" (12.3.7.4 GR11 a)) - and never numeric
      *> (8.3.3.6.3 SR1 a) admits only ZERO), asked of the ONE literal-alias resolution: INVOKE read
      *> the bare word as identifier-3 and answered "not defined".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1544N1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SA IS 66.
       REPOSITORY.
           CLASS CBV1544.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CBV1544.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE CBV1544 "NEW" RETURNING O.
           INVOKE O "M" USING BY VALUE SA.
           STOP RUN.
       END PROGRAM PB1544N1.

       IDENTIFICATION DIVISION.
       CLASS-ID. CBV1544 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LN PIC S9(4) COMP-5.
       PROCEDURE DIVISION USING BY VALUE LN.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS CBV1544.
*>--- test
*> id: pb1631-call-by-value-all-zero
*> rules: [SR-8.3.3.6.3-1]
*> portable: unverified
*>---
      *> kb/Work PB1631 - ISO 14.9.4.3 SR23: a BY VALUE literal-2 "shall be
      *> a numeric literal", and 8.3.3.6.3 SR1 a) admits only "ZERO (ZEROS,
      *> ZEROES) without the ALL phrase" where a literal is restricted to a
      *> numeric literal. ALL ZERO is therefore refused: COBOL1762. The
      *> former test asked only zeroWord(), which ALL ZERO also carries.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEG1631C.
       PROCEDURE DIVISION.
           CALL "NEG1631D" AS NESTED USING BY VALUE ALL ZERO
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEG1631D.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(4) BINARY.
       PROCEDURE DIVISION USING BY VALUE N.
           GOBACK.
       END PROGRAM NEG1631D.
       END PROGRAM NEG1631C.
*>--- test
*> id: pb218-all-zero-sign-condition
*> rules: [SR-8.3.3.6.3-1]
*> portable: unverified
*>---
      *> kb/Work PB1415 moved this to 2002+ with COBOL0902: the ALL half of SR1 a
      *> has a DERIVED edition edge (VCR Table 7 row 7.28) - at 85 ALL before a
      *> figurative word is redundant (CCVS-85 NC201A), so the 85 twin is legal
      *> (conformance/85/pb1415_all_zero_numeric_85).
      *> ISO 8.3.3.6.3 SR1 a: "If the literal is restricted to a numeric literal,
      *> the only figurative constant permitted is ZERO (ZEROS, ZEROES) WITHOUT
      *> the ALL phrase." A sign condition's operand is an arithmetic expression
      *> (8.8.4.7.3 SR1), and 8.8.1.1 enumerates what one may be - "a numeric
      *> literal, the figurative constant ZERO (ZEROS, ZEROES)" - so the literal
      *> here IS restricted to a numeric literal and the ALL phrase is barred,
      *> ZERO spelling included.
      *> The bar was QUOTED in the diagnostic and never enforced: the grammar has
      *> a distinct `ALL ZERO` alternative, so fig.ZERO() is non-null for
      *> ALL ZEROS and the screen's first arm admitted it. Measured before the
      *> fix: this program compiled clean and evaluated 0 > 0. kb/Work PB218.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB218N1.
       PROCEDURE DIVISION.
       MAIN.
           IF ALL ZEROS IS POSITIVE
               DISPLAY "T"
           ELSE
               DISPLAY "F"
           END-IF
           STOP RUN.
*>--- test
*> id: pb71-all-literal-mixed-class-concatenation
*> rules: [SR-8.3.3.6.3-2]
*> portable: unverified
*>---
      *> ISO 8.3.3.6.3 SR2 lets literal-1 be a concatenation expression, and 8.8.3.2 SR1 requires the operands of
      *> a concatenation to be of the same class - an alphanumeric "AB" and a national N"Q" are not. kb/Work
      *> PB71: COBOL1540 (the concatenation class-mismatch code) at bind.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB71NMIXED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AR PIC X(4).
       PROCEDURE DIVISION.
           MOVE ALL "AB" & N"Q" TO AR.
           STOP RUN.
*>--- test
*> id: pb71-all-literal-zero-length
*> rules: [SR-8.3.3.6.3-2]
*> portable: unverified
*>---
      *> ISO 8.3.3.6.3 SR2: literal-1 of the figurative ALL literal-1 "shall be neither a figurative constant nor
      *> a zero-length literal". kb/Work PB71: `MOVE ALL "" TO AR` compiled and stored spaces; COBOL1648 now.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB71NZERO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AR PIC X(4).
       PROCEDURE DIVISION.
           MOVE ALL "" TO AR.
           STOP RUN.
*>--- test
*> id: pb71-value-all-alphanumeric-on-national
*> rules: [SR-8.3.3.6.3-2]
*> portable: unverified
*>---
      *> ISO §2023:13.18.63.3 SR5: the VALUE of a national item shall be a national literal or a figurative constant;
      *> the figurative ALL "AB" carries an ALPHANUMERIC literal-1 (§2023:8.3.3.6.3 SR2 / MOVE §2023:14.9.25.4 GR7 Table 17 -
      *> its category is literal-1's), so it does not seed a national item. kb/Work PB71: the VALUE validator now
      *> classifies literal-1 through the ONE literal-class classifier and keeps this rejection (COBOL0898)
      *> while admitting ALL N"…" / NX"…" on the same item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB71NVALALNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NV PIC N(3) VALUE ALL "AB".
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb71_all_national_boolean_figurative
*> rules: [SR-8.3.3.6.3-2, GR-8.3.3.6.4-2, GR-8.3.3.6.4-3, GR-8.3.3.6.4-9, GR-14.9.25.4-7, FMT-8.3.3.6.2]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> kb/Work PB71. ISO §2023:8.3.3.6.3 SR2: for the figurative `ALL literal-1`,
      *> "Literal-1 shall be an alphanumeric, boolean, or national literal";
      *> §2023:8.3.3.6.4 GR2 repeats it to the width of the associated item;
      *> §2023:14.9.25.4 GR7 / Table 17 give the figurative literal-1's category, and
      *> §2023:14.9.25.3 Table 16 admits National→National and Boolean→Boolean;
      *> §2023:8.3.3.5.2 / §2023:8.3.3.4.2 make NX"…" / BX"…" (Format 2, hexadecimal) the
      *> SAME class as N"…" / B"…". Before this: `ALL N"…"` had no grammar arm
      *> (COBOL0001), `ALL B"…"` parsed and DIED AT RUN TIME (the figurative
      *> binder had two arms of four), and a VALUE clause refused NX"…" / BX"…"
      *> and every ALL literal because it classified the literal from its raw
      *> first two characters. Expected values: 'Q' is U+0051; BX"5" is B"0101";
      *> BX"A" is B"1010"; a boolean receiver wider than the pattern repeats it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB71ALLNATBOOL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NR  PIC N(3).
       01 BR  PIC 1(6).
       01 AR  PIC X(4).
       01 NV  PIC N(3) VALUE ALL N"Z".
       01 NX2 PIC N(2) VALUE NX"00410042".
       01 BV  PIC 1(4) VALUE ALL B"1".
       01 BX2 PIC 1(4) VALUE BX"A".
       01 BX3 PIC 1(6) VALUE ALL BX"5".
       01 AR7 PIC X(7).
       01 NR5 PIC N(5).
       01 BR5 PIC 1(5).
       01 AV  PIC X(5) VALUE ALL "A" & "B".
       01 NV2 PIC N(4) VALUE ALL N"Q" & N"R".
       PROCEDURE DIVISION.
      *> 1-2 — the note's repro and its hexadecimal-national twin.
           MOVE ALL N"Q" TO NR.
           IF NR = N"QQQ" DISPLAY "T1 [" NR "]" ELSE DISPLAY "T1 WRONG [" NR "]" END-IF.
           MOVE ALL NX"0051" TO NR.
           IF NR = N"QQQ" DISPLAY "T2 [" NR "]" ELSE DISPLAY "T2 WRONG [" NR "]" END-IF.
      *> 3-4 — the boolean member (a run-time death before) and its hexadecimal twin.
           MOVE ALL B"10" TO BR.
           IF BR = B"101010" DISPLAY "T3 [" BR "]" ELSE DISPLAY "T3 WRONG [" BR "]" END-IF.
           MOVE ALL BX"5" TO BR.
           IF BR = B"010101" DISPLAY "T4 [" BR "]" ELSE DISPLAY "T4 WRONG [" BR "]" END-IF.
      *> 5 — the figurative as a relation operand (§2023:8.8.4.2.2 Format 2, a boolean relation; §2023:8.8.2 lists
      *> "the figurative constant ALL literal, where literal is a boolean literal" as a boolean expression).
           MOVE ALL B"1" TO BR.
           IF BR = ALL B"1" DISPLAY "T5 ALL-ONES" ELSE DISPLAY "T5 WRONG" END-IF.
           IF NR = ALL N"Q" DISPLAY "T6 ALL-Q" ELSE DISPLAY "T6 WRONG" END-IF.
      *> 7-11 — VALUE clauses (§2023:13.18.63.3 SR5/SR10 — a national / boolean literal or a figurative constant).
           DISPLAY "T7 [" NV "]".
           DISPLAY "T8 [" NX2 "]".
           DISPLAY "T9 [" BV "]".
           DISPLAY "T10 [" BX2 "]".
           DISPLAY "T11 [" BX3 "]".
      *> 12 — a length-unspecified context takes the literal once (§2023:8.3.3.6.4 GR3c).
           DISPLAY "T12 [" ALL N"Q" "][" ALL B"01" "]".
      *> 13 — the alphanumeric control (ALL X"…" — the PB4 arm) is untouched.
           MOVE ALL X"51" TO AR.
           DISPLAY "T13 [" AR "]".
      *> 14-18 — literal-1 "may be a concatenation expression" (§2023:8.3.3.6.3 SR2): ALL binds the WHOLE
      *> concatenation (§2023:8.8.3.3 GR2 folds it to one literal), in every class, in a MOVE, a VALUE and a relation.
           MOVE ALL "AB" & "C" TO AR7.
           DISPLAY "T14 [" AR7 "]".
           MOVE ALL N"Q" & N"R" TO NR5.
           DISPLAY "T15 [" NR5 "]".
           MOVE ALL B"1" & B"0" TO BR5.
           DISPLAY "T16 [" BR5 "]".
           DISPLAY "T17 [" AV "] [" NV2 "]".
           IF AR7 = ALL "AB" & "C" DISPLAY "T18 EQ" ELSE DISPLAY "T18 WRONG" END-IF.
           GOBACK.
END PROGRAM PB71ALLNATBOOL.
