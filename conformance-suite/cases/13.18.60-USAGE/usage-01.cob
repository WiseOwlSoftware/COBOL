      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4201-usage-literal-names-the-usages-2023
      *> rules: [FMT-13.18.60.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4201 - the COBOL-2023 twin of
      *> pb4201-usage-literal-names-the-usages-85: the same refusal
      *> names the usages 2023 has (the 2002 BIT, NATIONAL, OBJECT and
      *> the pointer usages, the 2014 floating-point usages, the 2023
      *> MESSAGE-TAG). ISO 13.18.60.2 prints "[ USAGE IS ] usage"
      *> (cite.py --check 13.18.60.2 "USAGE" -> OK); 5.2.1 puts the
      *> elements in the general format's sequence (cite.py --check
      *> 5.2.1 "in the sequence given in the general format" -> OK).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4201U23.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X USAGE 5.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
      *>--- test
      *> id: pb4201-usage-literal-names-the-usages-85
      *> rules: [FMT-13.18.60.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4201 - a literal written where the USAGE clause
      *> expects a usage keyword is named by the diagnostic, with the
      *> usages the compile edition has. ISO 13.18.60.2 prints the
      *> clause as "[ USAGE IS ] usage" (cite.py --check 13.18.60.2
      *> "USAGE" -> OK) and 5.2.1 requires the elements of a general
      *> format "in the sequence given in the general format"
      *> (cite.py --check 5.2.1 "in the sequence given in the general
      *> format" -> OK), so the integer literal 5 after USAGE is no
      *> element of the format. DISPLAY is both a usage and a
      *> statement's verb; that shared word once made the position
      *> look like a statement position, which left the bare COBOL0001.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4201U85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X USAGE 5.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
      *>--- test
      *> id: pb4225-usage-literal-names-no-noise-word-2002
      *> rules: [FMT-13.18.60.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4225 - the COBOL-2002 twin of
      *> pb4201-usage-literal-names-the-usages-85, pinning the list of
      *> usages without the noise word IS. ISO 13.18.60.2 prints
      *> "[ USAGE IS ] usage" (cite.py --check 13.18.60.2 "USAGE" ->
      *> OK) and 8.3.2.4.3 calls an uppercase word that is not
      *> underlined an optional word that may be specified "with no
      *> effect on the semantics of the format" (cite.py --check
      *> 8.3.2.4.3 "uppercase words that are not underlined are called
      *> optional words" -> OK), so IS is no usage and the sentence
      *> does not offer it as an alternative to BINARY and the rest.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4225U02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X USAGE 5.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
      *>--- test
      *> id: pb4225-usage-literal-names-no-noise-word-2014
      *> rules: [FMT-13.18.60.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4225 - the COBOL-2014 twin of
      *> pb4225-usage-literal-names-no-noise-word-2002: the list adds
      *> the 2014 floating-point usages and, as at every edition, does
      *> not offer the optional word IS as a usage. ISO 13.18.60.2
      *> prints "[ USAGE IS ] usage" (cite.py --check 13.18.60.2
      *> "USAGE" -> OK); 8.3.2.4.3 (cite.py --check 8.3.2.4.3
      *> "uppercase words that are not underlined are called optional
      *> words" -> OK) makes IS optional.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4225U14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X USAGE 5.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
      *>--- test
      *> id: pb3517-no-sign-phrase-on-binary-usage
      *> rules: [FMT-13.18.60.2, GR-13.18.60.4-11]
      *> portable: unverified
      *>---
      *> ISO 13.18.60.2 general format (the printed page, rendered):
      *> WITH NO SIGN is printed only on the PACKED-DECIMAL line,
      *> "PACKED-DECIMAL [ WITH NO SIGN ]", and 13.18.60.4 GR11
      *> gives it its meaning there alone ("If the WITH NO SIGN
      *> phrase is specified the representation of the data item
      *> ... reserves no storage for representing any sign value").
      *> BINARY prints no such phrase. The refusal had no witness
      *> before kb/Work PB3517 swept the clause's phrases.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3517N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-B PIC 9(4) USAGE BINARY WITH NO SIGN VALUE 12.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY WS-B
           STOP RUN.
      *>--- test
      *> id: pb3517-sign-phrase-on-non-binary-usage
      *> rules: [FMT-13.18.60.2, GR-13.18.60.4-12]
      *> portable: unverified
      *>---
      *> ISO 13.18.60.2 general format (the printed page, rendered):
      *> the SIGNED / UNSIGNED choice is printed only after
      *> BINARY-CHAR, BINARY-SHORT, BINARY-LONG and BINARY-DOUBLE,
      *> and 13.18.60.4 GR12 tabulates "BINARY-CHAR UNSIGNED" and
      *> its siblings, no other usage. COMP, DISPLAY and
      *> PACKED-DECIMAL print no such phrase, so each of the three
      *> entries below is nonconforming; each fails alone if the
      *> phrase is accepted (and ignored) on its usage, as it was
      *> before kb/Work PB3517 (the program printed 07 AB -005).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3517N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-U PIC 9(2) USAGE COMP UNSIGNED VALUE 7.
       01 WS-X PIC X(2) USAGE DISPLAY SIGNED VALUE "AB".
       01 WS-P PIC S9(3) PACKED-DECIMAL UNSIGNED VALUE -5.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY WS-U " " WS-X " " WS-P
           STOP RUN.
      *>--- test
      *> id: pb3517_binary_sign_phrase
      *> rules: [FMT-13.18.60.2, GR-13.18.60.4-12]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO 13.18.60.2 general format (the printed page, rendered):
      *> BINARY-CHAR, BINARY-SHORT, BINARY-LONG and BINARY-DOUBLE
      *> each take "{ SIGNED | UNSIGNED }", SIGNED not underlined
      *> (an optional word, so no phrase means SIGNED) and
      *> UNSIGNED underlined. 13.18.60.4 GR12: "Any integer value of
      *> n within the specified range shall be expressible in the
      *> given usage", the table printing -2**7 < n < 2**7 for
      *> BINARY-CHAR SIGNED and 0 <= n < 2**8 for BINARY-CHAR
      *> UNSIGNED (the printed page sets the unsigned lower bound in
      *> a symbol font that renders as a pound sign), and so on for
      *> 2**15 / 2**16, 2**31 / 2**32 and 2**63 / 2**64. Each line
      *> below stores a value at an end of its usage's range,
      *> written with the phrase, without it, or with SIGNED
      *> explicitly, and fails if the value is not held exactly
      *> (an UNSIGNED item read as signed wraps negative).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3517P1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C-S  USAGE IS BINARY-CHAR SIGNED.
       01 C-D  USAGE BINARY-CHAR.
       01 C-U  BINARY-CHAR UNSIGNED.
       01 S-S  USAGE BINARY-SHORT SIGNED.
       01 S-U  USAGE BINARY-SHORT UNSIGNED.
       01 L-S  USAGE BINARY-LONG SIGNED.
       01 L-U  USAGE BINARY-LONG UNSIGNED.
       01 D-S  USAGE BINARY-DOUBLE SIGNED.
       01 D-U  USAGE BINARY-DOUBLE UNSIGNED.
       PROCEDURE DIVISION.
       MAIN.
           MOVE -127 TO C-S
           IF C-S = -127 DISPLAY "C-S OK" ELSE DISPLAY "C-S FAIL".
           MOVE 127 TO C-D
           IF C-D = 127 DISPLAY "C-D OK" ELSE DISPLAY "C-D FAIL".
           MOVE 255 TO C-U
           IF C-U = 255 DISPLAY "C-U OK" ELSE DISPLAY "C-U FAIL".
           MOVE -32767 TO S-S
           IF S-S = -32767 DISPLAY "S-S OK" ELSE DISPLAY "S-S FAIL".
           MOVE 65535 TO S-U
           IF S-U = 65535 DISPLAY "S-U OK" ELSE DISPLAY "S-U FAIL".
           MOVE -2147483647 TO L-S
           IF L-S = -2147483647
               DISPLAY "L-S OK" ELSE DISPLAY "L-S FAIL".
           MOVE 4294967295 TO L-U
           IF L-U = 4294967295
               DISPLAY "L-U OK" ELSE DISPLAY "L-U FAIL".
           MOVE -9223372036854775807 TO D-S
           IF D-S = -9223372036854775807
               DISPLAY "D-S OK" ELSE DISPLAY "D-S FAIL".
           MOVE 18446744073709551615 TO D-U
           IF D-U = 18446744073709551615
               DISPLAY "D-U OK" ELSE DISPLAY "D-U FAIL".
           GOBACK.
       END PROGRAM PB3517P1.
      *>--- test
      *> id: pb164_index_group_image
      *> rules: [GR-13.18.60.4-10, GR-14.9.11.4-6, DOC-A.1-211]
      *> accept: [2023]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB164IX.
      *> kb/Work PB164 + R40 (OWNER DECISION 2026-08-30) - AN INDEX
      *> DATA ITEM'S IMAGE IS ITS OCCURRENCE NUMBER AS AN 8-BYTE
      *> BIG-ENDIAN TWO'S-COMPLEMENT BINARY (A.1 ITEM 211, 4.2.16),
      *> SO AN INDEX-LEAF GROUP CROSSES MOVE-AS-GROUP AND CALL BY
      *> REFERENCE (14.2.3 GR8) LIKE EVERY OTHER PINNED FORM. THE
      *> BYTE ORDER IS DISCRIMINATED WITH FUNCTION ORD READS (BYTES
      *> 4-10 OF THE IMAGE ARE ZERO, BYTE 11 CARRIES OCCURRENCE 5);
      *> THE ROUND-TRIPPED VALUE IS OBSERVED ONLY THROUGH REFERENCES
      *> 13.18.60.3 SR10 PERMITS - SET AND A RELATION CONDITION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T.
          05 WS-E PIC X OCCURS 9 INDEXED BY IX.
       01 GI.
          05 GA PIC X(3) VALUE "ABC".
          05 GN USAGE INDEX.
       01 GI2.
          05 GA-2 PIC X(3).
          05 GN-2 USAGE INDEX.
       01 XI PIC X(11).
       01 WS-D PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           SET IX TO 5
           SET GN TO IX
           MOVE GI TO XI
           DISPLAY "B=[" FUNCTION ORD(XI(4:1)) " "
               FUNCTION ORD(XI(11:1)) "]"
           MOVE XI TO GI2
           SET IX TO GN-2
           MOVE 0 TO WS-D
           IF IX = 5
               MOVE 1 TO WS-D
           END-IF
           DISPLAY "RT=" WS-D " " GA-2
           CALL "SUBIX" USING GI
           SET IX TO GN
           IF IX = 7
               DISPLAY "CALL=7"
           END-IF
           GOBACK.
       END PROGRAM PB164IX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBIX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T2.
          05 WS-E2 PIC X OCCURS 9 INDEXED BY JX.
       LINKAGE SECTION.
       01 LGI.
          05 LGA PIC X(3).
          05 LGN USAGE INDEX.
       PROCEDURE DIVISION USING LGI.
       MAIN.
           SET JX TO 7
           SET LGN TO JX
           GOBACK.
       END PROGRAM SUBIX.
      *>--- test
      *> id: pb174-float-decimal-encoding-nonsupport
      *> rules: [GR-13.18.60.4-16, GR-13.18.60.4-17, GR-13.18.60.4-18, GR-13.18.60.4-20, DOC-A.1-47, DOC-A.1-48]
      *> portable: unverified
      *>---
      *> THE STAGE THE REJECT COMES FROM IS THE POINT OF THIS FIXTURE.
      *> "USAGE FLOAT-DECIMAL-16 BINARY-ENCODING" IS LEGAL 2014+ SOURCE
      *> - ISO 13.18.60.2 prints FLOAT-DECIMAL-16 with a bracketed
      *> choice-indicator group over { encoding-phrase,
      *> endianness-phrase }, and 5.2.6.4 makes each alternative
      *> optional and at most once. Before kb/Work PB174 the grammar
      *> carried no tail at all, so this failed as a raw PARSE error at
      *> the wrong stage. The honest reject is the DOCUMENTED
      *> non-support of the usage itself: Annex A.3 item 19 makes
      *> FLOAT-DECIMAL-16 processor-dependent and 13.18.60.4 GR17 pins
      *> it to 60559:2020 decimal64, which .NET has no type for.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB174N4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D USAGE FLOAT-DECIMAL-16 BINARY-ENCODING.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
      *>--- test
      *> id: pb174-endianness-phrase-on-comp1
      *> rules: [GR-13.18.60.4-19]
      *> portable: unverified
      *>---
      *> ISO 13.18.60.2 general format (verified against the printed
      *> page): the endianness-phrase is printed only on the five
      *> STANDARD floating-point usages. COMP-1 is not one of them
      *> (3.166/3.167), and 13.18.60.4 GR19c scopes the implied phrase
      *> the same way - GR13/GR21 leave COMP-1's representation to the
      *> implementor. kb/Work PB174.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB174N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C USAGE COMP-1 HIGH-ORDER-LEFT.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
      *>--- test
      *> id: pb174_float_item_endianness
      *> rules: [GR-13.18.60.4-19, DOC-A.1-48]
      *> accept: [2023]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB174FIEA.
       OPTIONS.
           FLOAT-BINARY DEFAULT IS HIGH-ORDER-RIGHT.
      *> kb/Work PB174 - THE PER-ITEM ENDIANNESS-PHRASE OF THE USAGE
      *> CLAUSE (13.18.60.2 GENERAL FORMAT, VERIFIED AGAINST THE
      *> PRINTED PAGE: "FLOAT-BINARY-32 [ ENDIANNESS-PHRASE ]"), AND
      *> ITS PRECEDENCE OVER THE OPTIONS-SUPPLIED IMPLIED PHRASE.
      *> THE PRECEDENCE IS NOT A PREFERENCE - 11.9.8.3 SR3 IMPLIES THE
      *> CLAUSE'S HIGH-ORDER-RIGHT ONLY FOR AN ITEM "IN WHICH AN
      *> ENDIANNESS-PHRASE IS NOT SPECIFIED", SO AN ITEM THAT WROTE
      *> ONE IS OUTSIDE THE RULE ALTOGETHER. 13.18.60.4 GR19a/b GIVE
      *> THE PHRASES THEIR MEANING: HIGH-ORDER-LEFT = BIG-ENDIAN,
      *> HIGH-ORDER-RIGHT = LITTLE-ENDIAN.
      *>
      *> EXPECTED VALUES ARE COMPUTED FROM THE STANDARD, NOT FROM A
      *> RUN. BINARY32 1.5 = 0x3FC00000 (60559:2020 3.4, GR14):
      *>   B32-L  ITEM SAYS HIGH-ORDER-LEFT  -> BIG    -> 3F C0 00 00
      *>   B32-D  ITEM SAYS NOTHING          -> OPTIONS -> 00 00 C0 3F
      *>   C1     COMP-1, GR13/GR21 IMPLEMENTOR PIN, GR19c SCOPES THE
      *>          CLAUSE TO THE STANDARD USAGES -> BIG -> 3F C0 00 00
      *> A ROUND-TRIP GOLDEN CANNOT SEE BYTE ORDER (BOTH LANES REVERSE
      *> - SELF-INVERSE), SO THE DISCRIMINATING LEG READS SINGLE BYTES
      *> WITH FUNCTION ORD (15.70 - ORDINAL POSITION, NATIVELY BYTE+1):
      *> ORD 0x3F = 64 AND ORD 0x00 = 1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GH.
          05 B32-L USAGE FLOAT-BINARY-32 HIGH-ORDER-LEFT VALUE 1.5.
          05 B32-D USAGE FLOAT-BINARY-32 VALUE 1.5.
          05 C1 USAGE COMP-1 VALUE 1.5.
       01 XH PIC X(12).
       PROCEDURE DIVISION.
       MAIN.
           MOVE GH TO XH
      *> BYTES 1-4: THE ITEM'S OWN HIGH-ORDER-LEFT WINS -> 3F C0 00 00.
           DISPLAY "L=[" FUNCTION ORD(XH(1:1)) " "
               FUNCTION ORD(XH(4:1)) "]"
      *> BYTES 5-8: NO PHRASE -> THE OPTIONS HIGH-ORDER-RIGHT IS
      *> IMPLIED (11.9.8.3 SR3) -> 00 00 C0 3F.
           DISPLAY "D=[" FUNCTION ORD(XH(5:1)) " "
               FUNCTION ORD(XH(8:1)) "]"
      *> BYTES 9-12: COMP-1 IS NOT A STANDARD BINARY FLOAT USAGE
      *> (3.166), SO NEITHER THE CLAUSE NOR A PHRASE REACHES IT.
           DISPLAY "C=[" FUNCTION ORD(XH(9:1)) " "
               FUNCTION ORD(XH(12:1)) "]"
      *> AND THE VALUE LANE IS UNDISTURBED IN BOTH DIRECTIONS.
           DISPLAY "V=[" B32-L " " B32-D " " C1 "]"
           GOBACK.
       END PROGRAM PB174FIEA.
      *>--- test
      *> id: pb174_float_item_endianness_default
      *> rules: [GR-13.18.60.4-19, DOC-A.1-48]
      *> accept: [2023]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB174FIED.
      *> kb/Work PB174 - THE OTHER ARM OF THE SAME DISPATCH. THE
      *> COMPANION GOLDEN pb174_float_item_endianness PINS AN ITEM
      *> HIGH-ORDER-LEFT BEATING AN OPTIONS HIGH-ORDER-RIGHT; THIS ONE
      *> PINS THE CONVERSE, WHICH A ONE-DIRECTION TEST WOULD LET A
      *> BACKWARDS MERGE PASS. THERE IS NO OPTIONS PARAGRAPH HERE, SO
      *> 11.9.8.3 SR1 GOVERNS: "WHEN THE FLOAT-BINARY CLAUSE IS NOT
      *> SPECIFIED, THE IMPLEMENTOR SHALL SPECIFY WHETHER THE
      *> HIGH-ORDER-LEFT PHRASE OR THE HIGH-ORDER-RIGHT PHRASE IS
      *> IMPLIED" - WiseOwl COBOL DOCUMENTS HIGH-ORDER-LEFT (CONFORMANCE
      *> ANNEX A.1 ITEM 48), SO THE IMPLIED PHRASE IS BIG-ENDIAN AND
      *> THE ITEM'S OWN HIGH-ORDER-RIGHT MUST OVERRIDE IT.
      *>
      *> EXPECTED VALUES COMPUTED FROM 60559:2020 3.4 + 13.18.60.4
      *> GR19a/b, NOT FROM A RUN. BINARY32 1.5 = 0x3FC00000;
      *> BINARY64 -2.25 = 0xC002000000000000 (GR15).
      *>   B32-R  ITEM SAYS HIGH-ORDER-RIGHT -> LITTLE -> 00 00 C0 3F
      *>   B32-D  ITEM SAYS NOTHING -> IMPLIED LEFT -> 3F C0 00 00
      *>   B64-R  ITEM SAYS HIGH-ORDER-RIGHT -> LITTLE -> 00 x6 02 C0
      *> FUNCTION ORD IS BYTE+1, SO ORD 0x3F = 64, ORD 0x00 = 1,
      *> ORD 0x02 = 3, ORD 0xC0 = 193.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GH.
          05 B32-R USAGE FLOAT-BINARY-32 HIGH-ORDER-RIGHT VALUE 1.5.
          05 B32-D USAGE FLOAT-BINARY-32 VALUE 1.5.
          05 B64-R USAGE FLOAT-BINARY-64 HIGH-ORDER-RIGHT VALUE -2.25.
       01 XH PIC X(16).
       PROCEDURE DIVISION.
       MAIN.
           MOVE GH TO XH
      *> BYTES 1-4: THE ITEM'S HIGH-ORDER-RIGHT BEATS THE IMPLIED
      *> HIGH-ORDER-LEFT -> 00 00 C0 3F.
           DISPLAY "R=[" FUNCTION ORD(XH(1:1)) " "
               FUNCTION ORD(XH(4:1)) "]"
      *> BYTES 5-8: NO PHRASE -> SR1'S DOCUMENTED DEFAULT, BIG-ENDIAN.
           DISPLAY "D=[" FUNCTION ORD(XH(5:1)) " "
               FUNCTION ORD(XH(8:1)) "]"
      *> BYTES 9-16: BINARY64 -2.25 LITTLE-ENDIAN -> LAST TWO 02 C0.
           DISPLAY "W=[" FUNCTION ORD(XH(9:1)) " "
               FUNCTION ORD(XH(15:1)) " " FUNCTION ORD(XH(16:1)) "]"
           DISPLAY "V=[" B32-R " " B32-D " " B64-R "]"
           GOBACK.
       END PROGRAM PB174FIED.
