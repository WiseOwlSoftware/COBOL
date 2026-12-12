*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb3370-object-computer-reserved-word-clause
*> rules: [FMT-12.3.6.2]
*> portable: unverified
*>---
      *> kb/Work PB3370 - the CLOSED ISO 12.3.6.2 general format: after OBJECT-COMPUTER.'s optional
      *> computer-name-1 stand only the CHARACTER CLASSIFICATION and PROGRAM COLLATING SEQUENCE clauses.
      *> GLOBAL is a reserved word the format does not print, written after the computer-name.  XYZ
      *> could be the computer-name or an unrecognized configuration paragraph, both readings fail at
      *> GLOBAL, and the parser's error-time prediction used to take the configuration section's: the
      *> refusal was a bare COBOL0307.  It is now refused BY NAME in the OBJECT-COMPUTER paragraph's
      *> format (COBOL1970), the one diagnostic, at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N3370OG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. XYZ GLOBAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "N3370OG".
           STOP RUN.
*>--- test
*> id: pb64t5-classification-twice
*> rules: [FMT-12.3.6.2]
*> portable: unverified
*>---
      *> ISO 12.3.6.2: the OBJECT-COMPUTER paragraph's clauses may each appear at most once (the bracket carries choice
      *> indicators - 5.2.6.4); a second CHARACTER CLASSIFICATION clause is COBOL2104 choice-alternative-repeated
      *> (kb/Work PB3133: counted by the ClauseCardinalities row, reported by the one choice-indicator reader;
      *> formerly COBOL1652)
      *> (kb/Work PB78 registered the code for the PCS; PB64 T5 gives the classification clause the same arm).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB64T5DUP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X CHARACTER CLASSIFICATION IS LOCALE
           CHARACTER CLASSIFICATION IS USER-DEFAULT.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb78-object-computer-clause-without-name-85
*> rules: [FMT-12.3.6.2]
*> portable: unverified
*>---
      *> X3.23-1985's OBJECT-COMPUTER format hung PROGRAM COLLATING SEQUENCE off a REQUIRED computer-name; ISO 12.3.6.2
      *> (2002+) makes the name optional. Below 2002 the name-less clause form is the introduction gate
      *> computer-name-optional-2002 (COBOL0900), never a bare parse error. kb/Work PB78.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB78N85.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS STANDARD-1.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb78-object-computer-duplicate-clause
*> rules: [FMT-12.3.6.2]
*> portable: unverified
*>---
      *> ISO 12.3.6.2's format encloses the OBJECT-COMPUTER clauses in choice indicators within brackets - 5.2.6.4:
      *> zero or more, EACH AT MOST ONCE, any order. A second PROGRAM COLLATING SEQUENCE clause is COBOL2104
      *> choice-alternative-repeated (kb/Work PB3133: counted by the ClauseCardinalities row, reported by the one
      *> choice-indicator reader; formerly COBOL1652).
      *> kb/Work PB78.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB78DUP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS AL
           PROGRAM COLLATING SEQUENCE IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS STANDARD-1.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb830-object-computer-unrecognized-clause
*> rules: [FMT-12.3.6.2]
*> portable: unverified
*>---
      *> kb/Work PB830 - the CLOSED ISO 12.3.6.2 general format (RENDERED, PDF p315 / folio 285): the
      *> OBJECT-COMPUTER paragraph is [computer-name-1] followed by the CHARACTER CLASSIFICATION and
      *> PROGRAM COLLATING SEQUENCE clauses and nothing else.  The token SINK that followed the name
      *> (kept for the deleted '85 MEMORY SIZE and SEGMENT-LIMIT clauses, never gated) swallowed
      *> WIBBLE WOBBLE at every edition; ISO 4.2.2 makes it a violation to be NAMED: COBOL1970.
      *> Rejected at 85 as well: X3.23-1985's clause list is MEMORY SIZE, PROGRAM COLLATING SEQUENCE
      *> and SEGMENT-LIMIT, and neither word is reserved at any edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB830OC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. IBM-370 WIBBLE WOBBLE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "PB830OC".
           STOP RUN.
*>--- test
*> id: pb3370-object-computer-period-missing
*> rules: [FMT-12.3.6.2, SR-12.3.6.3-4]
*> portable: unverified
*>---
      *> kb/Work PB3370 - ISO 12.3.6.3 SR4 lets the second period of the OBJECT-COMPUTER paragraph go only
      *> when neither computer-name-1 nor any of the optional clauses is specified.  Here a name and a
      *> PROGRAM COLLATING SEQUENCE clause are written and the period is not: the grammar superset-parses
      *> the period and ClosedFormatPass refuses its absence BY NAME at the clause (COBOL3408), at every
      *> edition, where it used to be a bare COBOL0307 at the SPECIAL-NAMES header.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N3370OP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. XYZ
           PROGRAM COLLATING SEQUENCE IS AL-REV
       SPECIAL-NAMES.
           ALPHABET AL-REV IS "Z" THRU "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "N3370OP".
           STOP RUN.
*>--- test
*> id: pb64t1_locale_declare
*> rules: [GR-12.3.6.4-12, SR-12.3.7.3-24, GR-12.3.7.4-5, GR-14.6.6-4, GR-14.6.6-5, DOC-A.1-181]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> ISO 12.3.7.2 — the SPECIAL-NAMES LOCALE clause, `LOCALE locale-name-1 IS {external-locale-name-1 | literal-4}`,
      *> and the NAMED form of the ALPHABET LOCALE phrase, `ALPHABET a IS LOCALE locale-name-2` (12.3.7.3 SR24) —
      *> increment T1 of docs/rearchitecture/DESIGN-locale-facility.md (kb/Work PB64; Annex A.4.9 item 10, the clause half).
      *>
      *> What each line proves:
      *>   ROOT   — the program collating sequence (CUR — IS LOCALE without a name, 12.3.7.4 GR7e) under the
      *>            harness's pinned user default (the root / INVARIANT order): n-tilde is n + tilde at the
      *>            secondary level, so "nz" > "nu-tilde" (z > u at level 1 decides).
      *>   ES1/2/3 — DETERMINATION L1: the external identification is NORMALIZED before lookup — the literal branch
      *>            "es_ES.UTF-8" (the .codeset suffix ignored), the external-locale-name word es_ES (a legal word,
      *>            8.3.2.1 admits the underscore), and the BCP-47 literal "es-ES" all identify ONE locale
      *>            (8.5.3.1 rule 2's "same external identification"): under each, SET LOCALE LC_COLLATE makes
      *>            n-tilde a PRIMARY after n (CLDR es: &N<ñ<<<Ñ), so "nz" < "nu-tilde".
      *>   NAMED  — an alphabet bound to a NAMED locale (SWE IS LOCALE SV) collates by THAT locale whatever the
      *>            current locale is: the SORT below names SWE in its COLLATING SEQUENCE while LC_COLLATE is
      *>            Spanish, and the Swedish order puts o-umlaut AFTER z (CLDR sv: &[before 1]ǀ<…<ö) — a
      *>            root/Spanish order would put "öre" before "zebra" (o + umlaut).
      *>   BACK   — SET LOCALE LC_COLLATE TO USER-DEFAULT restores the root order (14.9.39.4 GR23b).
      *> Non-ASCII appears only inside literals (UTF-8 source); every DISPLAY is ASCII.
      *> CLAUSE ORDER: the 12.3.7.2 format prints alphabet-name-clause BEFORE the LOCALE clause, and 5.2.1
      *> requires that sequence, so SWE's locale-name-2 is a FORWARD reference. This program used to write the
      *> LOCALE clauses first — non-conforming source, and the only order the compiler accepted (kb/Work PB1558).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB64T1DECL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X PROGRAM COLLATING SEQUENCE IS CUR.
       SPECIAL-NAMES.
           ALPHABET CUR IS LOCALE
           ALPHABET SWE IS LOCALE SV
           LOCALE ES1 IS "es_ES.UTF-8"
           LOCALE ES2 IS es_ES
           LOCALE ES3 IS "es-ES"
           LOCALE SV IS sv_SE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "PB64T1DECL.SRT".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC         PIC X(5).
       WORKING-STORAGE SECTION.
       01  A               PIC X(2) VALUE "nz".
       01  B               PIC X(2) VALUE "ñu".
       01  VERDICT         PIC X.
       01  EOF-FLAG        PIC X.
       PROCEDURE DIVISION.
       MAIN.
           PERFORM CMP
           DISPLAY "ROOT=" VERDICT
           SET LOCALE LC_COLLATE TO ES1
           PERFORM CMP
           DISPLAY "ES1=" VERDICT
           SET LOCALE LC_COLLATE TO ES2
           PERFORM CMP
           DISPLAY "ES2=" VERDICT
           SET LOCALE LC_COLLATE TO ES3
           PERFORM CMP
           DISPLAY "ES3=" VERDICT
           SORT SORT-FILE ON ASCENDING KEY SORT-REC
               COLLATING SEQUENCE IS SWE
               INPUT PROCEDURE IS FEED
               OUTPUT PROCEDURE IS DRAIN
           SET LOCALE LC_COLLATE TO USER-DEFAULT
           PERFORM CMP
           DISPLAY "BACK=" VERDICT
           STOP RUN.
       CMP.
           IF A < B MOVE "<" TO VERDICT ELSE MOVE ">" TO VERDICT END-IF.
       FEED.
           MOVE "zebra" TO SORT-REC  RELEASE SORT-REC
           MOVE "öre  " TO SORT-REC  RELEASE SORT-REC
           MOVE "apple" TO SORT-REC  RELEASE SORT-REC.
       DRAIN.
           MOVE "N" TO EOF-FLAG
           PERFORM UNTIL EOF-FLAG = "Y"
               RETURN SORT-FILE AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END PERFORM SHOW
               END-RETURN
           END-PERFORM.
       SHOW.
           IF SORT-REC = "zebra" DISPLAY "NAMED=zebra"
           ELSE IF SORT-REC = "apple" DISPLAY "NAMED=apple"
           ELSE DISPLAY "NAMED=o-umlaut-re" END-IF END-IF.
*>--- test
*> id: pb678_table_sort_key_class
*> rules: [GR-12.3.6.4-13, GR-14.9.40.4-5]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 14.9.40.4 GR5 - the SAME two-sequence rule, on the OTHER side of the format split and
      *> on the OTHER precedence step. gold/pb678_sort_national_key_collating pins GR5a (the
      *> statement phrase) for the FILE sort; this file pins GR5b (the PROGRAM collating sequences)
      *> for the FORMAT-2 TABLE sort, and the one place the two precedence steps meet: a statement
      *> phrase naming ONE class leaves the OTHER class on its program collating sequence.
      *>
      *> IT ALSO PINS THE CLASS GR5 NAMES NO SEQUENCE FOR THAT A KEY MAY BE. GR5 speaks only of "key
      *> data items of class alphabetic and class alphanumeric" and "key data items of class
      *> national"; GR19 sends the comparison itself to the relation-condition rules, where 8.8.4.2.4
      *> makes a numeric comparison algebraic - it may not be weighed. Before kb/Work PB678 the table
      *> sort applied the ONE resolved alphanumeric sequence to every non-numeric key; REV-AN below
      *> deliberately reorders the digits '1' and '0' so a numeric key read as characters would sort
      *> differently from its value. (A BOOLEAN key - an elementary bit item or a bit group - is not a
      *> legal key at all: 14.9.40.3 SR14 c) "Key data items shall not be of class boolean, object, or
      *> pointer", refused by negative/pb1173-sort-table-key-boolean; this file used to sort on one.)
      *>
      *> A NATIONAL GROUP KEY IS A NATIONAL OPERAND, NOT A BYTE IMAGE. 13.18.29.4 GR2b makes a
      *> GROUP-USAGE NATIONAL group "an elementary data item of usage national ... PICTURE N(m)",
      *> so its key value is its m national POSITIONS - the generated AsNat() - and it collates
      *> under the NATIONAL sequence. Read through AsImage() it would have been 2m UTF-16BE bytes
      *> under the ALPHANUMERIC sequence, the same defect one shape over (kb/Work PB327's channel).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB678TABNAT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. GENERIC-BOX
           PROGRAM COLLATING SEQUENCE
               FOR ALPHANUMERIC IS REV-AN
               FOR NATIONAL IS REV-NAT.
       SPECIAL-NAMES.
           ALPHABET REV-AN IS "CBA10"
           ALPHABET REV-NAT FOR NATIONAL IS N"BAC"
           ALPHABET NAT-PLAIN FOR NATIONAL IS NATIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> One table per leg: the element storage of a Format-2 sort is the TYPED record struct, and
      *> keeping the classes apart keeps each expected order derivable from one rule.
       01 TN-TAB.
          05 EN OCCURS 3 TIMES.
             10 TN PIC N(1).
             10 NP PIC X(3).
       01 TA-TAB.
          05 EA OCCURS 3 TIMES.
             10 TA PIC X(1).
             10 AP PIC X(3).
       01 TC-TAB.
          05 ENM OCCURS 3 TIMES.
             10 TC PIC 9(2).
             10 CP PIC X(3).
       01 TG-TAB.
          05 EG OCCURS 3 TIMES.
             10 TG GROUP-USAGE NATIONAL.
                15 TG1 PIC N(1).
             10 GP PIC X(3).
       PROCEDURE DIVISION.
       MAIN.
      *> LEG 1 - GR5b: no statement phrase, so the NATIONAL key takes the PROGRAM national
      *> collating sequence REV-NAT (N"BAC"): B < A < C.
           MOVE N"A" TO TN(1). MOVE "AAA" TO NP(1).
           MOVE N"B" TO TN(2). MOVE "BBB" TO NP(2).
           MOVE N"C" TO TN(3). MOVE "CCC" TO NP(3).
           SORT EN ON ASCENDING KEY TN.
           DISPLAY "T1=" NP(1) " " NP(2) " " NP(3).
      *> LEG 2 - GR5a OVERRIDES GR5b for the class it names: alphabet-name-2 NAT-PLAIN is the
      *> NATIVE national sequence, so this sort ignores the program's REV-NAT: A < B < C.
           MOVE N"A" TO TN(1). MOVE "AAA" TO NP(1).
           MOVE N"B" TO TN(2). MOVE "BBB" TO NP(2).
           MOVE N"C" TO TN(3). MOVE "CCC" TO NP(3).
           SORT EN ON ASCENDING KEY TN
               COLLATING SEQUENCE FOR NATIONAL IS NAT-PLAIN.
           DISPLAY "T2=" NP(1) " " NP(2) " " NP(3).
      *> LEG 3 - THE CONTROL for the alphanumeric half of the PROGRAM sequence: REV-AN ("CBA10")
      *> IS live and DOES apply to a key of class alphanumeric: C < B < A.
           MOVE "A" TO TA(1). MOVE "AAA" TO AP(1).
           MOVE "B" TO TA(2). MOVE "BBB" TO AP(2).
           MOVE "C" TO TA(3). MOVE "CCC" TO AP(3).
           SORT EA ON ASCENDING KEY TA.
           DISPLAY "T3=" AP(1) " " AP(2) " " AP(3).
      *> LEG 4 - a NUMERIC key takes NO sequence (GR5 names no sequence for class numeric; 8.8.4.2.4
      *> compares algebraic VALUES). Value order is 05 < 11 < 20, i.e. ONE < TWO < FOR. Under REV-AN
      *> the digit '1' sits at position 4 and '0' at position 5 (every other digit after them), so the
      *> keys read as CHARACTERS would order 11 < 05 < 20 - TWO ONE FOR - which is what a sort that
      *> weighed the key would answer.
           MOVE 05 TO TC(1). MOVE "ONE" TO CP(1).
           MOVE 20 TO TC(2). MOVE "FOR" TO CP(2).
           MOVE 11 TO TC(3). MOVE "TWO" TO CP(3).
           SORT ENM ON ASCENDING KEY TC.
           DISPLAY "T4=" CP(1) " " CP(2) " " CP(3).
      *> LEG 5 - a NATIONAL GROUP key (13.18.29.4 GR2b) under the program national sequence
      *> REV-NAT: B < A < C, the same answer LEG 1 gives for the elementary national key. The
      *> agreement IS the requirement - one operand rule, two spellings of the same operand.
           MOVE N"A" TO TG1(1). MOVE "AAA" TO GP(1).
           MOVE N"B" TO TG1(2). MOVE "BBB" TO GP(2).
           MOVE N"C" TO TG1(3). MOVE "CCC" TO GP(3).
           SORT EG ON ASCENDING KEY TG.
           DISPLAY "T5=" GP(1) " " GP(2) " " GP(3).
           GOBACK.
END PROGRAM PB678TABNAT.
*>--- test
*> id: pb3_ord_collating_tail
*> rules: [GR-12.3.6.4-2, GR-12.3.6.4-9, GR-12.3.6.4-11, RV-15.70.4-1, FMT-12.3.6.2]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> PB3 - ORD under a custom PROGRAM COLLATING SEQUENCE, including a character PAST the 256-entry
      *> alphanumeric weights table. ISO 12.3.7.4 GR7 1.3: "Any characters of the native collating sequence
      *> that are not specified in the literal phrase shall assume a position in the collating sequence that
      *> is greater than that of the highest character specified in this literal phrase. The relative order
      *> within the set of these unspecified characters is unchanged from the native collating sequence."
      *>
      *> Derivation for ALPHABET AL IS "A" ALSO "B" (12.3.7.4 GR7 1.6 - ALSO assigns ONE ordinal position):
      *>   {A,B} at 1 · 0x00..0x40 at 2..66 · 0x43..0xFF at 67..255 · then U+0100 at 256, U+0101 at 257,
      *>   ... and X"FF" (the byte 0xFF is U+FFFF, the last native character: the storage-byte law, kb/Work
      *>   PB2919) at 65535, since the 65,534 characters other than A and B take positions 2..65535.
      *> The old c+1 fallback returned 257 for U+0100, leaving ordinal 256 occupied by nothing - and 15.70.4
      *> r1 returns "the ordinal position", which a sequence containing a hole does not have.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3ORDPCS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. XX PROGRAM COLLATING SEQUENCE AL.
       SPECIAL-NAMES.
           ALPHABET AL IS "A" ALSO "B".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 HI  PIC X VALUE "ÿ".
       01 HV  PIC X VALUE X"FF".
       01 U   PIC X VALUE "Ā".
       01 U2  PIC X VALUE "ā".
       01 R   PIC 9(5).
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION ORD("A")
           DISPLAY R
           COMPUTE R = FUNCTION ORD("B")
           DISPLAY R
           COMPUTE R = FUNCTION ORD("C")
           DISPLAY R
           COMPUTE R = FUNCTION ORD(HI)
           DISPLAY R
           COMPUTE R = FUNCTION ORD(U)
           DISPLAY R
           COMPUTE R = FUNCTION ORD(U2)
           DISPLAY R
           COMPUTE R = FUNCTION ORD(HV)
           DISPLAY R
           GOBACK.
END PROGRAM PB3ORDPCS.
*>--- test
*> id: pb77_move_past_the_carrier
*> rules: [GR-12.3.6.4-4, GR-14.6.8.2-1, GR-14.6.8.2-2, GR-14.6.8.2-4, GR-14.6.13.1.3-8, DOC-A.1-70]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> PB77 - a value past the Int128 carrier lands its LOW-ORDER digits in a truncating store, never the
      *> saturation sentinel's. ISO 14.6.8.2 r1/r2/r4: a MOVE aligns the sending value by decimal point and
      *> transfers it "with zero fill or truncation on either end" - there is no size error in a MOVE. Before this
      *> landing MOVE FUNCTION NUMVAL-F("5E+30") TO PIC V9(9) stored 884105727 and TO PIC 9(5) stored 03715: the
      *> low digits of Int128.MaxValue (170141183460469231731687303715884105727), because the sender's rescale
      *> to the receiver's working scale SATURATED (the PB13 discipline for a CHECKED store, whose capacity check
      *> then raises) and the MOVE store kept v mod 10^digits of the sentinel. Every carrier now has two landing
      *> forms, chosen by the LANDING: checked (ON SIZE ERROR / EC-SIZE) saturates so the size error fires;
      *> unchecked (MOVE, the no-phrase store, INVOKE BY CONTENT) keeps the low-order digits - the SDIDI carrier's
      *> ToUnscaledChecked / ToUnscaled pair (PB74) applied to the native exact family and the float family.
      *>
      *> The float family's value IS a binary64 (CONFORMANCE.md item 92): 1.0E+40 as a double is exactly
      *> 10000000000000000303786028427003666890752, so its low-order digits are those - the same digits an
      *> in-carrier value has always landed (1.0E+25's 69664), continued past the carrier. Every expected value
      *> below is derived by exact arithmetic on the sending value, never observed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB77MOVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V9   PIC V9(9).
       01 X5   PIC 9(5).
       01 S5   PIC S9(5) SIGN LEADING SEPARATE.
       01 W31  PIC 9(31).
       01 ED   PIC ZZZZ9.
       01 D40  USAGE COMP-2 VALUE 1.0E+40.
       01 DN   USAGE COMP-2 VALUE -2.5E+40.
       PROCEDURE DIVISION.
      *> --- the exact family (NUMVAL-F) as a MOVE sender: 5E+30 has all-zero low digits ---
           MOVE FUNCTION NUMVAL-F("5E+30") TO V9
           DISPLAY "NVF-V9=" V9
           MOVE FUNCTION NUMVAL-F("5E+30") TO X5
           DISPLAY "NVF-X5=" X5
      *> a 31-digit significand times 10^3: -1234567890123456789012345678901000, low five digits 01000
           MOVE FUNCTION NUMVAL-F("-1234567890123456789012345678901E+3") TO S5
           DISPLAY "NVF-S5=" S5
      *> NUMVAL's 31-digit significand at the receiver's working scale is 40 digits: low five are 78901
           MOVE FUNCTION NUMVAL("1234567890123456789012345678901") TO X5
           DISPLAY "NV-X5=" X5
      *> --- the float family / a COMP-2 item as a MOVE sender, past the carrier ---
           MOVE D40 TO X5
           DISPLAY "D40-X5=" X5
           MOVE D40 TO V9
           DISPLAY "D40-V9=" V9
           MOVE D40 TO W31
           DISPLAY "D40-W31=" W31
           MOVE D40 TO ED
           DISPLAY "D40-ED=" ED
           MOVE DN TO S5
           DISPLAY "DN-S5=" S5
      *> --- the no-phrase arithmetic store is the same truncating landing (14.6.13.1.3 item 8) ---
           COMPUTE X5 = FUNCTION NUMVAL-F("5E+30")
           DISPLAY "CMP-NVF-X5=" X5
           COMPUTE X5 = D40
           DISPLAY "CMP-D40-X5=" X5
      *> FUNCTION ABS of a COMP-2 item returns that item's own binary64 value, negated (15.7.4 1) b)), so it lands as the
      *> item does (kb/Work PB4622; docs/CONFORMANCE.md, a value a function derives from a float ITEM's content): by the
      *> item's binary expansion, 25000000000000000155002161260194579873792, whose low five digits are 73792 - what the
      *> MOVE of DN itself (DN-S5 above) lands. Its 17-digit shortest decimal (00000) is an engine approximation's
      *> landing, which a function of a float ITEM is not.
           COMPUTE X5 = FUNCTION ABS(DN)
           DISPLAY "CMP-ABS-X5=" X5
           COMPUTE ED = D40
           DISPLAY "CMP-D40-ED=" ED
      *> --- the CHECKED landing is unchanged: the size error fires and the receiver is left alone ---
           MOVE 1 TO X5
           COMPUTE X5 = FUNCTION NUMVAL-F("5E+30")
               ON SIZE ERROR DISPLAY "SIZE-NVF=YES X5=" X5
               NOT ON SIZE ERROR DISPLAY "SIZE-NVF=NO X5=" X5
           END-COMPUTE
           COMPUTE X5 = D40
               ON SIZE ERROR DISPLAY "SIZE-D40=YES X5=" X5
               NOT ON SIZE ERROR DISPLAY "SIZE-D40=NO X5=" X5
           END-COMPUTE
           COMPUTE X5 = FUNCTION ABS(DN)
               ON SIZE ERROR DISPLAY "SIZE-ABS=YES X5=" X5
               NOT ON SIZE ERROR DISPLAY "SIZE-ABS=NO X5=" X5
           END-COMPUTE
           GOBACK.
END PROGRAM PB77MOVE.
*>--- test
*> id: pb64t5_case_locale_phrase
*> rules: [GR-12.3.6.4-5, GR-12.3.6.4-6, GR-12.3.6.4-7, GR-12.3.6.4-8, GR-14.6.6-2, RV-15.57.4-2, RV-15.57.4-3, RV-15.57.4-4, AR-15.97.3-1, RV-15.97.4-1, RV-15.97.4-2, RV-15.97.4-3, RV-15.97.4-4, FMT-12.3.6.2, FMT-15.57.2, FMT-15.97.2, DOC-A.1-35]
*> accept: [2014, 2023]
*> portable: unverified
*> main: yes
*>---
      *> ISO 15.97 UPPER-CASE / 15.57 LOWER-CASE with the LOCALE phrase (15.97.4 r2 / 15.57.4 r2 — Annex A.4.9 items 13 /
      *> 6), the implementor's correspondence when no locale is in effect (r4), and CHARACTER CLASSIFICATION IS LOCALE —
      *> the classification resolved from the locale CURRENT AT THE MODULE'S ACTIVATION (12.3.6.4 GR5 b / GR8; 14.6.6 r2)
      *> — increment T5 of docs/rearchitecture/DESIGN-locale-facility.md (kb/Work PB64). Every outcome is witnessed by
      *> FUNCTION ORD (U+0130 dotted capital I = ORD 305; U+0131 dotless small i = ORD 306; "I" = 74; "i" = 106).
      *>
      *> What each line proves:
      *>   PHRASE-UP / PHRASE-LO — the LOCALE phrase names a SPECIAL-NAMES locale-name: UPPER-CASE("i" LOCALE TR) → 305,
      *>           LOWER-CASE("I" LOCALE TR) → 306 whatever the current locale (r2).
      *>   OUTER-1 — the containing program's CHARACTER CLASSIFICATION IS LOCALE was resolved when IT was activated,
      *>           under the harness's pinned root: UPPER-CASE("i") without a phrase → "I" (74) — the root's mapping.
      *>   INNER   — after SET LOCALE LC_CTYPE TO TR the CALLed contained program (which inherits the clause, 12.3.6.4
      *>           GR1) resolves ITS classification at ITS activation → Turkish: UPPER-CASE("i") → 305.
      *>   OUTER-2 — back in the container, its classification is unchanged (GR8: effective with the module's INITIAL
      *>           state — the SET moved the run unit's LC_CTYPE, not a module's established classification) → 74.
      *>   PLAIN   — a program (the second top-level unit) with NO classification and no phrase: r4, the implementor's
      *>           correspondence — the invariant map — "i" → "I" (74) even while LC_CTYPE is Turkish.
      *> It is accepted from 2014, the edition that introduced the LOCALE phrase of UPPER-CASE / LOWER-CASE (kb/Work
      *> PB4311: the printed 2002 formats are ( argument-1 ) alone); the CHARACTER CLASSIFICATION half is a 2002 form,
      *> witnessed at 2002 by pb64t5_character_classification. The refusal below 2014 is
      *> pb4311-case-locale-phrase-below-2014.
      *> Non-ASCII appears only inside literals (UTF-8 source); every DISPLAY is ASCII.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB64T5PH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X CHARACTER CLASSIFICATION IS LOCALE.
       SPECIAL-NAMES.
           LOCALE TR IS "tr-TR".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S               PIC X(4).
       01  N               PIC 9(5).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION UPPER-CASE("i" LOCALE TR) TO S
           MOVE FUNCTION ORD(S(1:1)) TO N
           DISPLAY "PHRASE-UP=" N
           MOVE FUNCTION LOWER-CASE("I" LOCALE TR) TO S
           MOVE FUNCTION ORD(S(1:1)) TO N
           DISPLAY "PHRASE-LO=" N
           MOVE FUNCTION UPPER-CASE("i") TO S
           MOVE FUNCTION ORD(S(1:1)) TO N
           DISPLAY "OUTER-1=" N
           SET LOCALE LC_CTYPE TO TR
           CALL "PB64T5IN"
           MOVE FUNCTION UPPER-CASE("i") TO S
           MOVE FUNCTION ORD(S(1:1)) TO N
           DISPLAY "OUTER-2=" N
           CALL "PB64T5PL"
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB64T5IN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S               PIC X(4).
       01  N               PIC 9(5).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION UPPER-CASE("i") TO S
           MOVE FUNCTION ORD(S(1:1)) TO N
           DISPLAY "INNER=" N
           EXIT PROGRAM.
       END PROGRAM PB64T5IN.
       END PROGRAM PB64T5PH.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB64T5PL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S               PIC X(4).
       01  N               PIC 9(5).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION UPPER-CASE("i") TO S
           MOVE FUNCTION ORD(S(1:1)) TO N
           DISPLAY "PLAIN=" N
           EXIT PROGRAM.
       END PROGRAM PB64T5PL.
*>--- test
*> id: pb111_class_object_computer
*> rules: [GR-12.3.6.4-8, GR-12.3.6.4-11, GR-14.6.6-2]
*> accept: [2002, 2023]
*> portable: unverified
*> main: yes
*>---
      *> ISO 11.3 / 12.3.6: a CLASS-ID's ENVIRONMENT DIVISION — its OBJECT-COMPUTER paragraph's PROGRAM COLLATING SEQUENCE
      *> and CHARACTER CLASSIFICATION clauses — applies to the class's METHODS, each of which is a runtime element
      *> (14.6.6 r2 "On activation of a runtime element"; 12.3.6.4 GR8 / GR11). kb/Work PB111: both clauses used to be a
      *> Roslyn CS0103 on the emitted class (the program class alone declared __COLLATE / __CLASSIFY); the ONE
      *> ObjectComputerEmit helper now serves the program, instance and factory classes, and a method resolves its
      *> classification at ITS activation (an activation local — a method is re-entered on the same object).
      *>
      *> What each line proves:
      *>   CLS-UP  — a factory method of a class with CHARACTER CLASSIFICATION IS TR: UPPER-CASE("i") → U+0130 (ORD 305),
      *>             the Turkish LC_CTYPE (15.97.4 r3), witnessed by FUNCTION ORD.
      *>   CLS-REL — an object method of a class with PROGRAM COLLATING SEQUENCE IS REV ("Z" THRU "A"): "A" < "B" is FALSE
      *>             under REV (12.3.6.4 GR11 — the class's sequence governs the method's comparisons) → "GT".
      *>   PRG-REL — the invoking PROGRAM has no collating sequence: the same relation is TRUE natively → "LT".
      *> Every DISPLAY is ASCII.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB111MAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB111CLS
           CLASS PB111REV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S               PIC X(4).
       01  N               PIC 9(5).
       01  O               USAGE OBJECT REFERENCE PB111REV.
       PROCEDURE DIVISION.
           INVOKE PB111CLS "UPM" RETURNING S
           MOVE FUNCTION ORD(S(1:1)) TO N
           DISPLAY "CLS-UP=" N
           INVOKE PB111REV "NEW" RETURNING O
           INVOKE O "RELM" RETURNING S
           DISPLAY "CLS-REL=" S
           IF "A" < "B" MOVE "LT" TO S ELSE MOVE "GT" TO S END-IF
           DISPLAY "PRG-REL=" S
           STOP RUN.
       END PROGRAM PB111MAIN.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB111CLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X CHARACTER CLASSIFICATION IS TR.
       SPECIAL-NAMES.
           LOCALE TR IS "tr-TR".
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. UPM.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R               PIC X(4).
       PROCEDURE DIVISION RETURNING R.
       MAIN-P.
           MOVE FUNCTION UPPER-CASE("i") TO R.
       END METHOD UPM.
       END FACTORY.
       END CLASS PB111CLS.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB111REV INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X PROGRAM COLLATING SEQUENCE IS REV.
       SPECIAL-NAMES.
           ALPHABET REV IS "Z" THRU "A".
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. RELM.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R               PIC X(4).
       PROCEDURE DIVISION RETURNING R.
       MAIN-P.
           IF "A" < "B" MOVE "LT" TO R ELSE MOVE "GT" TO R END-IF.
       END METHOD RELM.
       END OBJECT.
       END CLASS PB111REV.
