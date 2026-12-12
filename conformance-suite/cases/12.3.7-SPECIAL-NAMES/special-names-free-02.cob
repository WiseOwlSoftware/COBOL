*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb101_ec_order_not_supported
*> rules: [GR-12.3.7.4-17, RV-15.85.4-2, DOC-A.1-42]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 15.85.4 rule 2: "If the cultural ordering table is not available on the processor, or the specified
      *> ordering level is not available, or the level number specified by argument-4 is not defined in the
      *> ordering table, the EC-ORDER-NOT-SUPPORTED exception condition is set to exist." Table 13 (14.6.13.1.6)
      *> makes it FATAL, so 14.6.13.1.3 #5 runs the applicable USE declarative and RESUME AT NEXT STATEMENT is
      *> what keeps the run unit alive.
      *>
      *> ⛔ THE POINT OF THIS GOLDEN IS THAT THE CONDITION IS *OBSERVED*, not merely registered. A registered
      *> exception-name with no raise site is a zero-fan-out result that reads as coverage (the standing rule in
      *> DESIGN-locale-facility 4.10). Two things are pinned: the raise itself, and the fact that the NAME is
      *> legal again at every naming site — >>TURN and USE both take it. It was refused BY NAME with COBOL1518
      *> until support for ISO/IEC 14651:2020 was claimed under Annex A.3 item 25 (kb/Work PB100 -> PB101 T7).
      *>
      *> 12.3.7.4 GR17 leaves the allowable content of literal-9 to the implementor, so "NO SUCH TABLE" is LEGAL
      *> source that this processor cannot resolve: the compile succeeds with the COBOL1662 advisory and the
      *> reference raises at run time. That is the whole point of the warning rather than an error.
      *>
      *> 15.85.4 r6 gives the returned value; with the condition raised and the declarative resuming at the next
      *> statement, the MOVE never completes, so R keeps its VALUE — displayed to prove the statement was
      *> interrupted rather than silently completed with a default.
       >>TURN EC-ORDER-NOT-SUPPORTED CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB101ECORD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ORDER TABLE BADT IS "NO SUCH TABLE".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X VALUE "?".
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ORDER-NOT-SUPPORTED.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE FUNCTION STANDARD-COMPARE("a" "b" BADT) TO R.
           DISPLAY "R=[" R "]".
           DISPLAY "AFTER".
           GOBACK.
END PROGRAM PB101ECORD.
*>--- test
*> id: pb3441_dynamic_length_structure_national_member
*> rules: [GR-12.3.7.4-18, GR-12.3.7.4-19, DOC-A.1-63]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB3441 (branch review R1-1) - a DYNAMIC-LENGTH NATIONAL item that is a MEMBER of a group record, and
      *> names a DYNAMIC LENGTH STRUCTURE, is framed in the record in the unit of its characters: two bytes a position
      *> (DOC-A.1-63; D-N1: UTF-16BE; docs/CONFORMANCE.md section 3 D-DL3).
      *> ISO 12.3.7.4 GR18: data described with a PREFIXED structure "is prefixed by a length field" (SHORT PREFIXED,
      *> two bytes, most significant first, DOC-A.1-205), counting character positions - so a two-position national
      *> value carries the field 0 2, and the data after it is the four bytes of its two positions.  GR19: a delimiter
      *> "shall directly follow the data", one character position of zero bits - for a national item two bytes, 0 0.
      *> The program never sees the frame (8.5.1.11.2), so the file is read back through a SECOND description of the
      *> same file (a dynamic-length record with no structure), and each byte's code (FUNCTION ORD less one) is shown.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM GR18, GR19 AND THE DETERMINATION - NOT FROM A RUN:
      *>   SHORT PREFIXED  SA N"AB" + SK "zz"   0 2 | 0 65 0 66 | 122 122            8 bytes
      *>   DELIMITED       DA N"A"  + DK "yy"   0 65 | 0 0 | 121 121                 6 bytes
      *> Read back through the typed descriptions each member returns at the length it was written with (8.5.1.10.4):
      *> SA = N"AB" (4 bytes), DA = N"A" (2 bytes), and the neighbours SK and DK are not displaced.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3441D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DYNAMIC LENGTH STRUCTURE DS-SHORT IS SHORT PREFIXED
           DYNAMIC LENGTH STRUCTURE DS-DELIM IS DELIMITED.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-SHORT ASSIGN TO "pb3441d1.seq"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F-DELIM ASSIGN TO "pb3441d2.seq"
               ORGANIZATION IS SEQUENTIAL.
           SELECT RAW-FILE ASSIGN USING RAW-NAME
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F-SHORT.
       01 R-SHORT.
          05 SA PIC N DYNAMIC LENGTH DS-SHORT LIMIT 5.
          05 SK PIC X(2).
       FD F-DELIM.
       01 R-DELIM.
          05 DA PIC N DYNAMIC LENGTH DS-DELIM LIMIT 5.
          05 DK PIC X(2).
       FD RAW-FILE.
       01 RAW PIC X DYNAMIC LENGTH.
       WORKING-STORAGE SECTION.
       01 RAW-NAME PIC X(20).
       01 I   PIC 9(4).
       01 N   PIC 999.
       01 CODE-VALUE PIC 9(4).
       01 LINE-LEN PIC 9(4).
       01 MORE PIC X VALUE "Y".
       01 L1  PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F-SHORT F-DELIM
           MOVE N"AB" TO SA
           MOVE "zz" TO SK
           WRITE R-SHORT
           MOVE N"A" TO DA
           MOVE "yy" TO DK
           WRITE R-DELIM
           CLOSE F-SHORT F-DELIM
           MOVE "pb3441d1.seq" TO RAW-NAME
           PERFORM DUMP-RAW
           MOVE "pb3441d2.seq" TO RAW-NAME
           PERFORM DUMP-RAW
           MOVE N"QQQQ" TO SA DA
           MOVE "WW" TO SK DK
           OPEN INPUT F-SHORT F-DELIM
           READ F-SHORT
           MOVE FUNCTION BYTE-LENGTH (SA) TO L1
           DISPLAY "SHORT " L1 " " SK
           IF SA = N"AB" DISPLAY "SA-OK" ELSE DISPLAY "SA-BAD" END-IF
           READ F-DELIM
           MOVE FUNCTION BYTE-LENGTH (DA) TO L1
           DISPLAY "DELIM " L1 " " DK
           IF DA = N"A" DISPLAY "DA-OK" ELSE DISPLAY "DA-BAD" END-IF
           CLOSE F-SHORT F-DELIM
           GOBACK.
       DUMP-RAW.
           OPEN INPUT RAW-FILE
           MOVE "Y" TO MORE
           PERFORM UNTIL MORE = "N"
               READ RAW-FILE
                   AT END MOVE "N" TO MORE
                   NOT AT END PERFORM SHOW-CODES
               END-READ
           END-PERFORM
           CLOSE RAW-FILE.
       SHOW-CODES.
           MOVE FUNCTION LENGTH(RAW) TO LINE-LEN
           DISPLAY "LEN " LINE-LEN " CODES" WITH NO ADVANCING
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > LINE-LEN
               COMPUTE CODE-VALUE = FUNCTION ORD(RAW(I:1)) - 1
               MOVE CODE-VALUE TO N
               DISPLAY " " N WITH NO ADVANCING
           END-PERFORM
           DISPLAY " ".
       END PROGRAM PB3441D.
*>--- test
*> id: pb829_dynamic_length_structure
*> rules: [GR-12.3.7.4-18, SR-13.18.19.3-2, FMT-12.3.7.2]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB829 (finisher) - the SPECIAL-NAMES dynamic-length-structure-clause, ISO 12.3.7.2:
      *>   DYNAMIC LENGTH [STRUCTURE] dynamic-length-structure-name-1 [IS]
      *>       { |[SIGNED] [SHORT] PREFIXED| |DELIMITED| } | physical-structure-name-1
      *> (STRUCTURE and IS un-underlined; PREFIXED/DELIMITED in choice indicators - one or more, any
      *> order).  It had no grammar at all: `DYNAMIC LENGTH STRUCTURE DLS1 IS PREFIXED.` was COBOL0001,
      *> and a DYNAMIC LENGTH clause naming a structure was refused as "not yet supported".
      *> What the declaration decides is OBSERVABLE: ISO 8.5.1.10.1 makes an item's maximum size the
      *> smallest of its LIMIT phrase, "the largest integer that can be stored in an item of the usage
      *> specified in the PREFIXED phrase", and the implementor maximum; 12.3.7.4 GR18 sizes the length
      *> field (SHORT PREFIXED 65535, SIGNED SHORT PREFIXED 32767, PREFIXED / SIGNED PREFIXED past any
      *> 70000).  A 70000-character sender therefore stores 65535, 32767, all 70000 (DELIMITED has no
      *> length field) and 70000 (PREFIXED + DELIMITED, 32-bit field) characters, and a LIMIT phrase
      *> below the field's capacity still wins (10).  The contained program references a name its
      *> container declares (ISO 8.4.6.1 - configuration-section names reach contained elements).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB829DL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DYNAMIC LENGTH STRUCTURE DS-SHORT IS SHORT PREFIXED
           DYNAMIC LENGTH DS-SS SIGNED SHORT PREFIXED
           DYNAMIC LENGTH STRUCTURE DS-DELIM DELIMITED
           DYNAMIC LENGTH STRUCTURE DS-BOTH IS DELIMITED PREFIXED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BIG     PIC X(70000) VALUE ALL "Z".
       01 D-SHORT PIC X DYNAMIC LENGTH DS-SHORT.
       01 D-SS    PIC X DYNAMIC LENGTH DS-SS.
       01 D-DELIM PIC X DYNAMIC LENGTH DS-DELIM.
       01 D-BOTH  PIC X DYNAMIC LENGTH DS-BOTH.
       01 D-LIM   PIC X DYNAMIC LENGTH DS-SHORT LIMIT IS 10.
       01 N-OUT   PIC 9(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE BIG TO D-SHORT D-SS D-DELIM D-BOTH D-LIM.
           MOVE FUNCTION LENGTH(D-SHORT) TO N-OUT.
           DISPLAY "SHORT PREFIXED        " N-OUT.
           MOVE FUNCTION LENGTH(D-SS) TO N-OUT.
           DISPLAY "SIGNED SHORT PREFIXED " N-OUT.
           MOVE FUNCTION LENGTH(D-DELIM) TO N-OUT.
           DISPLAY "DELIMITED             " N-OUT.
           MOVE FUNCTION LENGTH(D-BOTH) TO N-OUT.
           DISPLAY "PREFIXED DELIMITED    " N-OUT.
           MOVE FUNCTION LENGTH(D-LIM) TO N-OUT.
           DISPLAY "LIMIT 10              " N-OUT " [" D-LIM "]".
           CALL "PB829DLN".
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB829DLN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N-BIG   PIC X(40000) VALUE ALL "Q".
       01 N-D     PIC X DYNAMIC LENGTH DS-SS.
       01 N-OUT   PIC 9(5).
       PROCEDURE DIVISION.
           MOVE N-BIG TO N-D.
           MOVE FUNCTION LENGTH(N-D) TO N-OUT.
           DISPLAY "CONTAINED DS-SS       " N-OUT.
           GOBACK.
       END PROGRAM PB829DLN.
       END PROGRAM PB829DL.
*>--- test
*> id: pb64t1-locale-literal-sr10
*> rules: [GR-12.3.7.4-5]
*> portable: unverified
*>---
      *> ISO 12.3.7.3 SR10: "literal-4 shall be alphanumeric or national" - a numeric literal as the external
      *> identification draws the ONE SPECIAL-NAMES text-literal rule (COBOL0898) the ORDER TABLE clause's literal-9
      *> shares (kb/Work PB64 T1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB64T1SR10.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE FR IS 42.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb2763_locale_modifier_availability
*> rules: [GR-12.3.7.4-5, GR-14.9.39.4-24, RV-15.51.4-3]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB2763. ISO §2023:12.3.7.4 GR5 — "The implementor specifies the allowable external-locale-names
      *> and the allowable content of literal-4"; WiseOwl COBOL's specification is DESIGN-locale-facility
      *> DETERMINATION L1: a POSIX "@modifier" that is a CLDR collation type becomes the -u-co- extension, and
      *> "any other modifier makes the locale unavailable". §2023:14.9.39.4 GR24 — "If the locale specified by
      *> locale-name-1 is not available, the EC-LOCALE-MISSING exception condition is set to exist" — and
      *> §2023:15.51.4 RV3 — "If the locale associated with locale-name-1 is not available, the EC-LOCALE-MISSING
      *> exception condition is set to exist".
      *> THE DEFECT: "es_ES@nosuchmod" normalized to the tag es-ES@nosuchmod, which no CLDR file names, but the
      *> .tailor lookup falls back to the tag's language and es.tailor is embedded, so the locale was AVAILABLE
      *> (Spanish) — no condition at SET LOCALE, none at LOCALE-COMPARE. A tag whose subtags are not RFC 5646
      *> subtags (one to eight letters or digits) now names no locale (LocaleTag.IsWellFormed).
      *> What each line proves (checking on; the USE declarative observes the fatal condition and RESUME AT
      *> NEXT STATEMENT continues, as pb64t1_ec_locale_missing does):
      *>   HANDLED / SET=done    SET LOCALE LC_COLLATE TO BM raises EC-LOCALE-MISSING.
      *>   HANDLED / BM=?        LOCALE-COMPARE under BM raises it at use; the MOVE is interrupted, R keeps "?".
      *>   TRAD=>                "es_ES@traditional" IS a collation type: es-ES-u-co-traditional, available, and
      *>                         traditional Spanish orders "ch" as its own letter after every "c" word: "ch" > "cz".
      *>   MODERN=<              "es_ES" (modern Spanish): "ch" < "cz", letter by letter.
       >>TURN EC-LOCALE-MISSING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2763MOD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE BM IS "es_ES@nosuchmod"
           LOCALE TR IS "es_ES@traditional"
           LOCALE MD IS "es_ES".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R               PIC X VALUE "?".
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE-MISSING.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SET LOCALE LC_COLLATE TO BM
           DISPLAY "SET=done"
           MOVE FUNCTION LOCALE-COMPARE("ch" "cz" BM) TO R
           DISPLAY "BM=" R
           MOVE FUNCTION LOCALE-COMPARE("ch" "cz" TR) TO R
           DISPLAY "TRAD=" R
           MOVE FUNCTION LOCALE-COMPARE("ch" "cz" MD) TO R
           DISPLAY "MODERN=" R
           GOBACK.
END PROGRAM PB2763MOD.
*>--- test
*> id: pb100-picture-locale-format-2
*> rules: [GR-12.3.7.4-5, SR-13.18.40.3-34]
*> portable: unverified
*>---
      *> ISO 1989:2023 13.18.40.3 SR34 - each of '+', '.', the currency symbol may appear ONLY ONCE in a
      *> format 2 character-string: +$$9.99 carries two currency symbols (there is NO floating insertion in
      *> format 2 - the currency string's position, length and characters are the LOCALE's, 13.18.40.5 r9).
      *> COBOL1673 names the sub-rule. (kb/Work PB64 T6 - the fixture's former P1, `+$9.9 LOCALE SIZE IS
      *> 10`, is LEGAL format 2 and moved to the positive golden pb64t6_picture_locale_smoke; pre-T6 both
      *> drew the documented-non-support COBOL1518, deleted with the claim.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB100PL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE FR IS "fr_FR".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P2 PICTURE IS +$$9.99 LOCALE IS FR SIZE 12.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb1095-class-in-also-group-through
*> rules: [GR-12.3.7.4-7]
*> portable: unverified
*>---
      *> kb/Work PB1095 - ISO 12.3.7.4 GR12: "the contiguous characters in the native character set beginning with the
      *> character specified by the value of literal-5, and ending with the character specified by the value of
      *> literal-6" (cite.py --check 12.3.7.4 "the contiguous characters in the native character set beginning with the
      *> character specified by the value of literal-5, and ending with the character specified by the value of
      *> literal-6"). Under IN, ordinal 1 of AL = "B" ALSO "A" ALSO "Z" names THREE characters (GR7 k6), so there is no
      *> ONE character to begin the run: the specification defines no such run and the bound is refused, naming GR12,
      *> rather than silently taking literal-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB1095TH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS "B" ALSO "A" ALSO "Z" "C" "D"
           CLASS C1 IS 1 THRU 3 IN AL.
       DATA DIVISION.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb1095_class_in_also_group
*> rules: [GR-12.3.7.4-7]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1095 - ISO 12.3.7.4 GR7 k6 + GR12 a: a CLASS clause's numeric literal under IN names EVERY character
      *> at that ordinal of the coded character set, not only literal-1 of an ALSO group.
      *> GR7 k6 (cite.py --check 12.3.7.4 "the characters of the native character set specified by the value of
      *> literal-1 and literal-3 are assigned to the same ordinal position"): AL = "B" ALSO "A" ALSO "Z" puts B, A and
      *> Z at ordinal position 1 of AL's coded character set. GR12 a (cite.py --check 12.3.7.4 "the ordinal number of a
      *> character within the relevant native character set, or, when the IN phrase is specified, within the character
      *> set referenced by alphabet-name-4"): CLASS C1 IS 1 IN AL therefore consists of B, A and Z - and only for a
      *> SYMBOLIC CHARACTERS reference is "only literal-1 used" (the last sentence of k6; SB below is B alone).
      *> The singular "a character" of GR12 a leaves the reading open; the plural one is taken because the other would
      *> make k6's SYMBOLIC-CHARACTERS-only exception redundant (docs/CONFORMANCE.md DOC-A.1-186).
      *> Positions after the group are untouched: ordinal 2 is the next specified character, "C" (SECOND).
      *> What each line proves (a wrong answer on any one prints the other word):
      *>   B-IN-C1 / A-IN-C1 / Z-IN-C1 - all three group members are in the class (A and Z were dropped before).
      *>   Q-NOT-C1 - a character outside the group is not.
      *>   C-NOT-C1 / C-IN-C2 - ordinal 2 is C alone, so the neighbouring position is not swallowed by the group.
      *>   SB-IS-B - SYMBOLIC CHARACTERS SB IS 1 IN AL is the exception's own case: B only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1095GRP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS "B" ALSO "A" ALSO "Z" "C"
           CLASS C1 IS 1 IN AL
           CLASS C2 IS 2 IN AL
           SYMBOLIC CHARACTERS SB IS 1 IN AL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CA PIC X VALUE "A".
       01  CB PIC X VALUE "B".
       01  CZ PIC X VALUE "Z".
       01  CQ PIC X VALUE "Q".
       01  CC PIC X VALUE "C".
       01  SBV PIC X VALUE SB.
       PROCEDURE DIVISION.
           IF CB IS C1 DISPLAY "B-IN-C1" ELSE DISPLAY "B-NOT-C1" END-IF
           IF CA IS C1 DISPLAY "A-IN-C1" ELSE DISPLAY "A-NOT-C1" END-IF
           IF CZ IS C1 DISPLAY "Z-IN-C1" ELSE DISPLAY "Z-NOT-C1" END-IF
           IF CQ IS C1 DISPLAY "Q-IN-C1" ELSE DISPLAY "Q-NOT-C1" END-IF
           IF CC IS C1 DISPLAY "C-IN-C1" ELSE DISPLAY "C-NOT-C1" END-IF
           IF CC IS C2 DISPLAY "C-IN-C2" ELSE DISPLAY "C-NOT-C2" END-IF
           IF CA IS C2 DISPLAY "A-IN-C2" ELSE DISPLAY "A-NOT-C2" END-IF
           IF SBV = "B" DISPLAY "SB-IS-B" ELSE DISPLAY "SB-NOT-B" END-IF
           GOBACK.
END PROGRAM PB1095GRP.
*>--- test
*> id: pb4463-symbolic-characters-in-undeclared-alphabet
*> rules: [GR-12.3.7.4-7]
*> portable: unverified
*>---
      *> ISO §2023:12.3.7.4 GR7 (cite.py --check 12.3.7.4 "An alphabet-name referenced in the class condition, in the CLASS
      *> clause in the data division, in a SYMBOLIC CHARACTERS clause, or in the CODE-SET clause of a file description
      *> entry references a coded character set" -> OK 7)): the alphabet-name of the IN phrase of a SYMBOLIC CHARACTERS
      *> clause references a coded character set, so it shall be an alphabet-name the ALPHABET clause declares.
      *> NOSUCH is declared by no ALPHABET clause, so the clause is refused (COBOL5985, kb/Work PB4463).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4463SY.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    SYMBOLIC CHARACTERS FOR ALPHANUMERIC SC1 ARE 1 IN NOSUCH.
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
*>--- test
*> id: pb770_alphabet_ordinal_above_latin1
*> rules: [GR-12.3.7.4-7]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB770 - an ALPHABET literal phrase may name ANY character of the native alphanumeric character
      *> set, which is the 65,536 UTF-16 code units. `305 THRU 300` names U+0130 down to U+012B (ISO 12.3.7.4
      *> GR7 k1a: "The ordinal number of a character within the native character set, if the literal is
      *> numeric"), and k5 gives that descending run successive ASCENDING positions 0..5.
      *>
      *> Every OTHER character then follows in unchanged native relative order (k3), starting at position 6 -
      *> so the ASCII block is shifted by exactly six and keeps its own order. ORD reports position + 1
      *> (15.70.1 "The lowest ordinal position is 1"; 15.70.4 r1 for an alphanumeric argument):
      *>     '+' U+002B -> 6 + 43 = 49 -> 50        '0' U+0030 -> 6 + 48 = 54 -> 55
      *>     'A' U+0041 -> 6 + 65 = 71 -> 72        and 8.8.4.2.7 makes "0" < "+" FALSE.
      *>
      *> The builder used to mask each ordinal to 8 bits into a 256-wide table, so this clause silently became
      *> `'0' THRU '+'` and REVERSED them: 6, 1, 66, REVERSED. All four lines discriminate.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB770ORD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. XX
           PROGRAM COLLATING SEQUENCE IS ALF.
       SPECIAL-NAMES.
           ALPHABET ALF IS 305 THRU 300.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N          PIC 9(6).
       01 C-PLUS     PIC X VALUE "+".
       01 C-ZERO     PIC X VALUE "0".
       PROCEDURE DIVISION.
           MOVE FUNCTION ORD("+") TO N
           DISPLAY "ORD-PLUS=" N
           MOVE FUNCTION ORD("0") TO N
           DISPLAY "ORD-ZERO=" N
           MOVE FUNCTION ORD("A") TO N
           DISPLAY "ORD-A=" N
           IF C-ZERO < C-PLUS
               DISPLAY "ORDER=REVERSED"
           ELSE
               DISPLAY "ORDER=NATIVE"
           END-IF
           GOBACK.
END PROGRAM PB770ORD.
*>--- test
*> id: pb59_char_representative
*> rules: [GR-12.3.7.4-7, AR-15.15.3-2, RV-15.15.4-1, RV-15.15.4-2, DOC-A.1-90]
*> accept: [2002]
*> portable: unverified
*>---
      *> PB59 / RV-15.15.4-1, RV-15.15.4-2, AR-15.15.3-2 — CHAR under an ALSO-collapsing alphabet:
      *> the representative, the tail arithmetic, and the domain bound, all §2023:12.3.7.4 GR7 1.3/1.6.
      *> ALPHABET AL IS "C" ALSO "A" ALSO "B": three characters share position 0 (literal-1 "C" is
      *> "the first character defined" — §2023:15.15.4 RV2's CHAR(1), NOT the lowest-coded member); the
      *> remaining 253 Latin-1 units take positions 1..253 (nextFree 254); every code unit above the
      *> 256-block continues at 254+ in native order, so CHAR(255) = U+0100 (pre-fix: the EC default,
      *> ORD 34) and the sequence has 254 + 65280 = 65534 positions (§2023:15.15.3 AR2: ordinal 65534 legal,
      *> 65535 refused — pre-fix the bound was inverted: 255 refused, 65536 admitted). Every value
      *> derived independently (python oracle, PB59-3 apply plan). ORD legs are the encoding-immune
      *> witnesses; the IF leg proves the comparison arm agrees with ORD about the tail.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB59CHREP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. GENERIC-PC
           PROGRAM COLLATING SEQUENCE IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS "C" ALSO "A" ALSO "B".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C1    PIC X.
       01 ORDV  PIC 9(6).
       PROCEDURE DIVISION.
           MOVE FUNCTION CHAR(1) TO C1
           DISPLAY "CH1  =[" C1 "]"
           COMPUTE ORDV = FUNCTION ORD(FUNCTION CHAR(255))
           DISPLAY "OR255=" ORDV
           COMPUTE ORDV = FUNCTION ORD(FUNCTION CHAR(257))
           DISPLAY "OR257=" ORDV
           COMPUTE ORDV = FUNCTION ORD(FUNCTION CHAR(65534))
           DISPLAY "ORMAX=" ORDV
           MOVE FUNCTION CHAR(65535) TO C1
           IF C1 = SPACE
               DISPLAY "OVER =DEFAULT"
           ELSE
               DISPLAY "OVER =VALUE"
           END-IF
           COMPUTE ORDV = FUNCTION ORD("A")
           DISPLAY "ORDA =" ORDV
           COMPUTE ORDV = FUNCTION ORD("D")
           DISPLAY "ORDD =" ORDV
           IF FUNCTION CHAR(255) < FUNCTION CHAR(256)
               DISPLAY "CMP  =LT"
           ELSE
               DISPLAY "CMP  =GE"
           END-IF
           GOBACK.
END PROGRAM PB59CHREP.
*>--- test
*> id: l1_alphabet_ucs4_utf8_utf16_correspondence
*> rules: [GR-12.3.7.4-7, DOC-A.1-188]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:12.3.7.4 GR7 f/g/h — SPECIAL-NAMES ALPHABET clause, UCS-4 / UTF-8 / UTF-16
      *> phrases: the correspondence with the native character set (Annex A.1 item 188;
      *> docs/CONFORMANCE.md DOC-A.1-188).
      *>
      *> THE RULES.
      *>   f) "When the UCS-4 phrase is specified, the coded character set referenced shall be
      *>      as specified in ISO/IEC 10646 as UTF-32. Each character of UTF-32 is associated
      *>      with a corresponding character of the native national character set. The
      *>      implementor shall specify the correspondence between the characters of UTF-32
      *>      and the characters of the native national character set. ..."
      *>   g) "When the UTF-8 phrase is specified ... The association is the same as the
      *>      association for the UCS-32 character from which the UTF-8 character was
      *>      transformed."
      *>   h) "When the UTF-16 phrase is specified ... The association is the same as the
      *>      association for the UTF-32 character from which the UTF-16 character was
      *>      transformed."
      *> Table 6 makes all three references to a CODED CHARACTER SET, so the observation
      *> point is the coded-set surface, not a collating surface. §2023:12.3.7.4 GR11 c is the
      *> surface used here: "When NATIONAL is specified, the value of figurative constant
      *> symbolic-character-1 is the internal representation of the character at ordinal
      *> position integer-1 in the native national character set or, if the IN phrase is
      *> specified, in the character set referenced by alphabet-name-3." §2023:12.3.7.3 SR16 f1
      *> requires that alphabet to define a NATIONAL character set, which all three phrases
      *> do. So `SYMBOLIC CHARACTERS FOR NATIONAL s IS n IN a` NAMES the character at ordinal
      *> n of a, and FUNCTION ORD then reports which NATIVE national character that is —
      *> §2023:15.70.4 RV2 reads the national program collating sequence, which is left NATIVE here,
      *> and §2023:12.3.7.4 GR6 makes the native ordinal association the implementor's ("The
      *> implementor shall define the order of characters within the native alphanumeric
      *> coded character set and the native national coded character set, associating each
      *> character with an ordinal position within the character set"). WiseOwl COBOL's
      *> determination is UTF-16 code units in code-unit order, so the native ordinal of a
      *> character is its code unit + 1 (§2023:15.70.1 "The lowest ordinal position is 1").
      *> Each printed number is therefore THE CORRESPONDENCE GR7 asks the implementor to
      *> document, read out of the compiler.
      *>
      *> A / S - the correspondence on the shared BMP range, at two ordinals, in all three
      *>     sets. Ordinal 66 is the 66th character of each set = U+0041, native ordinal 66;
      *>     ordinal 353 is U+0160, native ordinal 353. The determination is the IDENTITY
      *>     over U+0000..U+D7FF, and the non-ASCII probe is what makes that a measurement
      *>     rather than an accident of the ASCII range.
      *> E - THE DISCRIMINATOR, and it is pure rule text. The characters of UTF-32 (and hence
      *>     of UTF-8, by g's "same association") are the ISO/IEC 10646 SCALAR VALUES; the
      *>     surrogate code points U+D800..U+DFFF are not characters of those sets. Ordinals
      *>     1..55296 are therefore U+0000..U+D7FF and ordinal 55297 is the NEXT scalar value,
      *>     U+E000 — whose native ordinal is 57344 + 1 = 57345. A UCS-4 or UTF-8 coded set
      *>     built as a plain 0-origin table over code units would answer 55297 instead. The
      *>     UTF-16 phrase is deliberately NOT probed at this ordinal: the native national set
      *>     is code units and the standard's own transformation wording leaves that shape a
      *>     separate question, so this golden claims only what f and g settle.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1ALPH01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET W16 FOR NATIONAL IS UTF-16
           ALPHABET U32 FOR NATIONAL IS UCS-4
           ALPHABET U08 FOR NATIONAL IS UTF-8
           SYMBOLIC CHARACTERS FOR NATIONAL A16 IS 66 IN W16
           SYMBOLIC CHARACTERS FOR NATIONAL A32 IS 66 IN U32
           SYMBOLIC CHARACTERS FOR NATIONAL A08 IS 66 IN U08
           SYMBOLIC CHARACTERS FOR NATIONAL S16 IS 353 IN W16
           SYMBOLIC CHARACTERS FOR NATIONAL S32 IS 353 IN U32
           SYMBOLIC CHARACTERS FOR NATIONAL S08 IS 353 IN U08
           SYMBOLIC CHARACTERS FOR NATIONAL E32 IS 55297 IN U32
           SYMBOLIC CHARACTERS FOR NATIONAL E08 IS 55297 IN U08.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NC PIC N(1).
       01 R  PIC 9(6).
       PROCEDURE DIVISION.
       MAIN.
           MOVE A16 TO NC
           MOVE FUNCTION ORD(NC) TO R
           DISPLAY "A16=" R
           MOVE A32 TO NC
           MOVE FUNCTION ORD(NC) TO R
           DISPLAY "A32=" R
           MOVE A08 TO NC
           MOVE FUNCTION ORD(NC) TO R
           DISPLAY "A08=" R
           MOVE S16 TO NC
           MOVE FUNCTION ORD(NC) TO R
           DISPLAY "S16=" R
           MOVE S32 TO NC
           MOVE FUNCTION ORD(NC) TO R
           DISPLAY "S32=" R
           MOVE S08 TO NC
           MOVE FUNCTION ORD(NC) TO R
           DISPLAY "S08=" R
           MOVE E32 TO NC
           MOVE FUNCTION ORD(NC) TO R
           DISPLAY "E32=" R
           MOVE E08 TO NC
           MOVE FUNCTION ORD(NC) TO R
           DISPLAY "E08=" R
           GOBACK.
END PROGRAM L1ALPH01.
