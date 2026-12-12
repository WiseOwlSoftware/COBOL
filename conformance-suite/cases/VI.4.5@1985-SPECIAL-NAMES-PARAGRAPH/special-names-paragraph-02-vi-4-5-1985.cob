      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_bf03_03
      *> rules: [1985-GR-VI.4.5.4-7]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION ORD) and fixes none: without a
      *> PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION ORD returns "the
      *> ordinal position of argument-1 in the collating sequence for
      *> the program" (§1989:A.2.31.4 RV1). No portable program
      *> observes the expected lines, so the test stays out of the
      *> portable suite and WiseOwl alone runs it.
      *> §1985:VI.4.5.4 GR7 - HIGH-VALUE and LOW-VALUE written as
      *> literals in the SPECIAL-NAMES paragraph are the characters with
      *> the highest and lowest positions in the NATIVE collating
      *> sequence. AL lists "B" HIGH-VALUE "A" LOW-VALUE, so native
      *> ordinal 65536 (NHI, §1985:VI.4.5.4 GR8) takes position 2 and
      *> native ordinal 1 (NLO) position 4 of the program collating
      *> sequence; ORD and the comparisons fail if either figurative
      *> constant resolved to any other character.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0303.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL
           PROGRAM COLLATING SEQUENCE IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS "B" HIGH-VALUE "A" LOW-VALUE
           SYMBOLIC CHARACTERS NHI NLO ARE 65536 1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  XH PIC X.
       01  XL PIC X.
       01  XA PIC X VALUE "A".
       01  N5 PIC 9(5).
       01  N5-E PIC ZZZZ9.
       PROCEDURE DIVISION.
       P1.
           MOVE NHI TO XH.
           MOVE NLO TO XL.
           COMPUTE N5 = FUNCTION ORD(XH).
           MOVE N5 TO N5-E
           DISPLAY "ORD-NHI=" N5-E.
           COMPUTE N5 = FUNCTION ORD(XL).
           MOVE N5 TO N5-E
           DISPLAY "ORD-NLO=" N5-E.
           COMPUTE N5 = FUNCTION ORD(XA).
           MOVE N5 TO N5-E
           DISPLAY "ORD-A=" N5-E.
           IF XH < XA
               DISPLAY "NHI-LT-A"
           ELSE
               DISPLAY "NHI-NOT-LT-A".
           IF XL > XA
               DISPLAY "NLO-GT-A"
           ELSE
               DISPLAY "NLO-NOT-GT-A".
           DISPLAY "LV=" LOW-VALUE.
           EXIT PROGRAM.
       END PROGRAM G85BF0303.
      *>--- test
      *> id: g85_bf03_04
      *> rules: [1985-GR-VI.4.5.4-8, 1985-GR-VI.4.5.4-9]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The test DISPLAYs a
      *> symbolic-character, which "represents the character whose
      *> ordinal position in the native character set is specified by
      *> integer-1" (§1985:VI.4.5.4 GR8), so the character shown is the
      *> native set's, the implementor's. No portable program observes
      *> the expected lines, so the test stays out of the portable
      *> suite and WiseOwl alone runs it.
      *> §1985:VI.4.5.4 GR8 - without IN, symbolic-character-1 is the
      *> character at native ordinal integer-1 (SA: 66, "A"); with IN,
      *> integer-1 is the ordinal in alphabet-name-2's character set
      *> (S1 S2 S3: 1 2 3 IN AL2 = "Q" "R" "S", ALSO "T" sharing
      *> ordinal 2 with "R" and literal-1 alone represents it, GR4d 6;
      *> SB: 67 IN STD, STANDARD-1 = X3.4, its 67th character "B").
      *> GR9 - the internal representation is that of the native
      *> character, so each compares equal to the native literal. A
      *> compiler that read IN ordinals as native ordinals prints
      *> control characters, or "T" for S2, and fails the EQ lines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0304.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL2 IS "Q" "R" ALSO "T" "S"
           ALPHABET STD IS STANDARD-1
           SYMBOLIC CHARACTERS SA IS 66
           SYMBOLIC CHARACTERS S1 S2 S3 ARE 1 2 3 IN AL2
           SYMBOLIC CHARACTERS SB IS 67 IN STD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X1 PIC X.
       01  X3 PIC X(3).
       01  W3 PIC X(3) VALUE ALL S2.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "SA=" SA " S=" S1 S2 S3 " SB=" SB.
           MOVE SA TO X1.
           IF X1 = "A" DISPLAY "SA-EQ" ELSE DISPLAY "SA-NE".
           MOVE S2 TO X1.
           IF X1 = "R" DISPLAY "S2-EQ" ELSE DISPLAY "S2-NE".
           MOVE SB TO X1.
           IF X1 = "B" DISPLAY "SB-EQ" ELSE DISPLAY "SB-NE".
           MOVE ALL S1 TO X3.
           DISPLAY "ALL-S1=" X3 " W3=" W3.
           EXIT PROGRAM.
       END PROGRAM G85BF0304.
      *>--- test
      *> id: g85_bf07_04
      *> rules: [1985-SR-VI.4.5.3-1]
      *> accept: [85]
      *>---
      *> §1985:VI.4.5.3 SR1 - "If implementor-name-1 references an
      *> external switch, the associated mnemonic-name may be specified
      *> only in the SET statement." The rule grants the form: the
      *> mnemonic-name of a switch IS legal as the operand of a SET
      *> statement (format 3, §1985:VI.4.5.4 GR3: "the status of that
      *> switch may be altered by execution of a format 3 SET
      *> statement"). SWITCH-3 and SWITCH-4 are switches WiseOwl's SET
      *> may reference (§1985:VI.6.23.3 SR5 leaves which to the
      *> implementor; docs/CONFORMANCE.md DOC-A.1-191: every one of
      *> SWITCH-0..36 may be SET). Their status is read through the
      *> condition-names (§1985:VI.4.5.4 GR2), never through the
      *> mnemonic-name, and only after a SET, since the initial status
      *> comes from outside the program.
      *> L1 - SET SW3 TO ON: SW3-ON true, SW3-OFF false.
      *> L2 - SET SW3 TO OFF: SW3-OFF true.
      *> L3 - one SET of two mnemonic-names, two TO phrases (the
      *>   format's repeated braces): SW3 ON and SW4 OFF.
      *> L4 - SET SW3 SW4 TO ON: both ON.
      *> A compiler that refused the mnemonic in SET rejects legal
      *> source; one that ignored the SET prints a wrong status.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0704.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-3 IS SW3 ON STATUS IS SW3-ON OFF STATUS IS SW3-OFF
           SWITCH-4 IS SW4 ON STATUS IS SW4-ON OFF STATUS IS SW4-OFF.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET SW3 TO ON.
           IF SW3-ON
               DISPLAY "L1 SW3=ON"
           ELSE
               DISPLAY "L1 SW3=NOT-ON".
           IF SW3-OFF
               DISPLAY "L1 SW3-OFF=TRUE"
           ELSE
               DISPLAY "L1 SW3-OFF=FALSE".
           SET SW3 TO OFF.
           IF SW3-OFF
               DISPLAY "L2 SW3=OFF"
           ELSE
               DISPLAY "L2 SW3=NOT-OFF".
           SET SW3 TO ON SW4 TO OFF.
           IF SW3-ON AND SW4-OFF
               DISPLAY "L3 SW3=ON SW4=OFF"
           ELSE
               DISPLAY "L3 WRONG".
           SET SW3 SW4 TO ON.
           IF SW3-ON AND SW4-ON
               DISPLAY "L4 SW3=ON SW4=ON"
           ELSE
               DISPLAY "L4 WRONG".
           EXIT PROGRAM.
       END PROGRAM G85BF0704.
      *>--- test
      *> id: 1985-SR-VI_4_5_3-11
      *> rules: [1985-SR-VI.4.5.3-11]
      *> portable: unverified
      *>---
      *> §1985:VI.4.5.3 SR11 (THE SPECIAL-NAMES PARAGRAPH). A refusal:
      *> the rule forbids line 6 of the program below, and WiseOwl
      *> refuses it at 85 with COBOL1671 there; a compiler that accepts
      *> it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CLSTST.
000300 ENVIRONMENT DIVISION.
000400 CONFIGURATION SECTION.
000500 SPECIAL-NAMES.
000600     CLASS MYCLASS IS "AB" THROUGH "Z".
000700 DATA DIVISION.
000800 WORKING-STORAGE SECTION.
000900 01  X PIC X VALUE "B".
001000 PROCEDURE DIVISION.
001100 P1.
001200     DISPLAY "OK".
001300     STOP RUN.
      *>--- test
      *> id: 1985-SR-VI_4_5_3-2
      *> rules: [1985-SR-VI.4.5.3-2]
      *> portable: unverified
      *>---
      *> §1985:VI.4.5.3 SR2 (THE SPECIAL-NAMES PARAGRAPH). A refusal:
      *> the rule forbids line 6 of the program below, and WiseOwl
      *> refuses it at 85 with COBOL2241 there; a compiler that accepts
      *> it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SNTEST.
000300 ENVIRONMENT DIVISION.
000400 CONFIGURATION SECTION.
000500 SPECIAL-NAMES.
000600     CONSOLE IS CONS ON STATUS IS CONS-ON.
000700 PROCEDURE DIVISION.
000800 P1.
000900     DISPLAY "OK" UPON CONS.
001000     STOP RUN.
      *>--- test
      *> id: g85_f07_01
      *> rules: [1985-SR-VI.4.5.3-5]
      *> portable: unverified
      *>---
      *> §1985:VI.4.5.3 SR5 - literal-1 of the ALPHABET clause names
      *> SYM-A, a symbolic-character figurative constant this paragraph
      *> declares: "Literal-1, literal-2, literal-3, literal-4, and
      *> literal-5 must not specify a symbolic-character figurative
      *> constant." A refusal: a compiler that accepts line 17 fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0701.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALPH-1 IS SYM-A "B" "C"
           SYMBOLIC CHARACTERS SYM-A IS 66.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "DONE".
           STOP RUN.
      *>--- test
      *> id: g85_f07_02
      *> rules: [1985-SR-VI.4.5.3-5]
      *> portable: unverified
      *>---
      *> §1985:VI.4.5.3 SR5 - literal-4 of the CLASS clause names
      *> SYM-A, a symbolic-character figurative constant the SYMBOLIC
      *> CHARACTERS clause before it declares: "Literal-1, literal-2,
      *> literal-3, literal-4, and literal-5 must not specify a
      *> symbolic-character figurative constant." A refusal: a
      *> compiler that accepts line 19 fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0702.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-A IS 66
           CLASS CLS-1 IS SYM-A "X".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "DONE".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VI_4_5_3-7
      *> rules: [1985-SR-VI.4.5.3-7]
      *> portable: unverified
      *>---
      *> §1985:VI.4.5.3 SR7 (THE SPECIAL-NAMES PARAGRAPH). A refusal:
      *> the rule forbids line 6 of the program below, and WiseOwl
      *> refuses it at 85 with COBOL1670 there; a compiler that accepts
      *> it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYMDUP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-A SYM-A ARE 66 67.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "DONE".
           STOP RUN.
