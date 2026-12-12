      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1c35_unstring_or_operands_equal
      *> rules: [GR-14.9.48.4-1]
      *> accept: [85, 2002]
      *>---
      *> ISO §2023:14.9.48.4 GR1 — rules for DELIMITED BY operands apply to
      *>   OR ones
      *> "All references to identifier-2 and literal-1 apply equally to
      *> identifier-3 and literal-2, respectively, and all recursions
      *>   thereof."
      *> OK  §2023:14.9.48.4 GR1  (General rules)
      *> Every delimiter below that matches is an OR operand
      *>   (identifier-3 or
      *> literal-2); the DELIMITED BY operand "#" never occurs in S.
      *>   Rules
      *> stated only for identifier-2/literal-1 must therefore apply to
      *>   them:
      *> OK  §2023:14.9.48.4 GR7 (ALL) "one occurrence or two or more
      *>   contiguous
      *>     occurrences of literal-1 (figurative constant or not) or
      *>       the
      *>     content of the data item referenced by identifier-2 are
      *>       treated
      *>     as if they were only one occurrence" + one occurrence is
      *>       moved
      *>     to identifier-5 (GR7 second paragraph, GR11d).
      *> OK  §2023:14.9.48.4 GR9 "all of the characters shall be present in
      *>     contiguous positions of the sending item, and in the order
      *>     given, to be recognized as a delimiter" (identifier-3
      *>       "-+").
      *> OK  §2023:14.9.48.4 GR11b "the examination proceeds left to right
      *>   until
      *>     a delimiter specified by either literal-1 or the value of
      *>       the
      *>     data item referenced by identifier-2 is encountered"
      *> GR7 first paragraph: the figurative constant SPACE (literal-2)
      *> stands for a single-character alphanumeric literal.
      *> Derivation. S = "AB**CD-+EF GH" (13 chars). DELIMITED BY "#"
      *> OR ALL "*" OR W-DL (= "-+") OR SPACE; E1..E4 preset to "@@".
      *> R1=[AB  ] E1=[* ] C1=2  "**" at 3-4 is ONE delimiter (ALL on
      *>     literal-2); one occurrence "*" moved to E1 PIC XX.
      *> R2=[CD  ] E2=[-+] C2=2  identifier-3 "-+" at 7-8, a
      *>   two-character
      *>     delimiter moved whole to E2.
      *> R3=[EF  ] E3=[  ] C3=2  SPACE at 11 is the delimiter; " " moved
      *>   to
      *>     E3 PIC XX with space fill.
      *> R4=[GH  ] E4=[  ] C4=2  "GH" ends at the end of S: E4 space
      *>   filled.
      *> If ALL were ignored on the OR operand, R2 would be space-filled
      *> (two contiguous delimiters, GR8) and "CD" would land in R3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C35B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S    PIC X(13) VALUE "AB**CD-+EF GH".
       01 W-DL PIC XX VALUE "-+".
       01 R1 PIC X(4).
       01 R2 PIC X(4).
       01 R3 PIC X(4).
       01 R4 PIC X(4).
       01 E1 PIC XX VALUE "@@".
       01 E2 PIC XX VALUE "@@".
       01 E3 PIC XX VALUE "@@".
       01 E4 PIC XX VALUE "@@".
       01 C1 PIC 9.
       01 C2 PIC 9.
       01 C3 PIC 9.
       01 C4 PIC 9.
       01  C1-E PIC X.
       01  C2-E PIC X.
       01  C3-E PIC X.
       01  C4-E PIC X.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           UNSTRING S DELIMITED BY "#" OR ALL "*" OR W-DL OR SPACE
               INTO R1 DELIMITER IN E1 COUNT IN C1
                    R2 DELIMITER IN E2 COUNT IN C2
                    R3 DELIMITER IN E3 COUNT IN C3
                    R4 DELIMITER IN E4 COUNT IN C4
           END-UNSTRING
           MOVE C1 TO C1-E
           DISPLAY "R1=[" R1 "] E1=[" E1 "] C1=" C1-E
           MOVE C2 TO C2-E
           DISPLAY "R2=[" R2 "] E2=[" E2 "] C2=" C2-E
           MOVE C3 TO C3-E
           DISPLAY "R3=[" R3 "] E3=[" E3 "] C3=" C3-E
           MOVE C4 TO C4-E
           DISPLAY "R4=[" R4 "] E4=[" E4 "] C4=" C4-E
           EXIT PROGRAM.
       END PROGRAM L1C35B.
      *>--- test
      *> id: l1c35_unstring_or_delimiter_sequence
      *> rules: [GR-14.9.48.4-10]
      *> accept: [85, 2002]
      *>---
      *> ISO §2023:14.9.48.4 GR10 — OR'd delimiters: one match, no shared
      *>   characters,
      *> applied in the sequence written
      *> "When two or more delimiters are specified in the DELIMITED BY
      *>   phrase,
      *> an OR condition exists between them. Each delimiter is compared
      *>   to
      *> the sending field. If a match occurs, the character(s) in the
      *>   sending
      *> field is considered to be a single delimiter. No character(s)
      *>   in the
      *> sending field shall be considered a part of more than one
      *>   delimiter.
      *> Each delimiter is applied to the sending field in the sequence
      *> specified in the UNSTRING statement."
      *> OK  §2023:14.9.48.4 GR10  (General rules)  [both quoted sentences
      *>   checked]
      *> OK  §2023:14.9.48.4 GR11b "the examination proceeds left to right
      *>   until
      *>     a delimiter specified by either literal-1 or the value of
      *>       the
      *>     data item referenced by identifier-2 is encountered"
      *> OK  §2023:14.9.48.4 GR11f "further examined beginning with the
      *>   first
      *>     character position to the right of the delimiter"
      *> OK  §2023:14.9.48.4 GR8 two contiguous delimiters space-fill the
      *>   area.
      *> Receivers R1..R3 PIC X(3) preset "***", D1..D3 PIC XX preset
      *>   "##".
      *> Q1 "XABY" BY "A" OR "AB": at position 2 "A" is applied first
      *>   and
      *>    matches: R1 "X" D1 "A"; examination resumes at "B": R2 "BY",
      *>    D2 spaces (end of S); R3/D3 untouched.
      *>    -> Q1 [X  ][A ][BY ][  ][***][##]
      *> Q2 same S BY "AB" OR "A": "AB" is applied first at position 2:
      *>    R1 "X" D1 "AB", R2 "Y" D2 spaces.
      *>    -> Q2 [X  ][AB][Y  ][  ][***][##]
      *>    (Q1/Q2 differ only in the written sequence; a longest-match
      *>      or
      *>    last-listed rule prints the same line twice.)
      *> Q3 "XAYZ" BY "Y" OR "A": the left-to-right examination meets
      *>   "A"
      *>    (position 2) before "Y": R1 "X" D1 "A"; "Y" follows at once
      *>      (two
      *>    contiguous delimiters): R2 spaces D2 "Y"; R3 "Z" D3 spaces.
      *>    -> Q3 [X  ][A ][   ][Y ][Z  ][  ]
      *>    (searching all of S for "Y" first would give R1 "XA".)
      *> Q4 "XABCY" BY "AB" OR "BC": "AB" matches at 2-3; its "B" may
      *>   not
      *>    also begin "BC", so examination resumes at "C": R1 "X" D1
      *>      "AB",
      *>    R2 "CY" D2 spaces.
      *>    -> Q4 [X  ][AB][CY ][  ][***][##]
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C35F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S4 PIC X(4) VALUE "XABY".
       01 S4B PIC X(4) VALUE "XAYZ".
       01 S5 PIC X(5) VALUE "XABCY".
       01 R1 PIC X(3).
       01 R2 PIC X(3).
       01 R3 PIC X(3).
       01 D1 PIC XX.
       01 D2 PIC XX.
       01 D3 PIC XX.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           PERFORM PRESET
           UNSTRING S4 DELIMITED BY "A" OR "AB"
               INTO R1 DELIMITER IN D1 R2 DELIMITER IN D2
                    R3 DELIMITER IN D3
           END-UNSTRING
           DISPLAY "Q1 [" R1 "][" D1 "][" R2 "][" D2 "][" R3 "][" D3 "]"
           PERFORM PRESET
           UNSTRING S4 DELIMITED BY "AB" OR "A"
               INTO R1 DELIMITER IN D1 R2 DELIMITER IN D2
                    R3 DELIMITER IN D3
           END-UNSTRING
           DISPLAY "Q2 [" R1 "][" D1 "][" R2 "][" D2 "][" R3 "][" D3 "]"
           PERFORM PRESET
           UNSTRING S4B DELIMITED BY "Y" OR "A"
               INTO R1 DELIMITER IN D1 R2 DELIMITER IN D2
                    R3 DELIMITER IN D3
           END-UNSTRING
           DISPLAY "Q3 [" R1 "][" D1 "][" R2 "][" D2 "][" R3 "][" D3 "]"
           PERFORM PRESET
           UNSTRING S5 DELIMITED BY "AB" OR "BC"
               INTO R1 DELIMITER IN D1 R2 DELIMITER IN D2
                    R3 DELIMITER IN D3
           END-UNSTRING
           DISPLAY "Q4 [" R1 "][" D1 "][" R2 "][" D2 "][" R3 "][" D3 "]"
           EXIT PROGRAM.
       PRESET.
           MOVE "***" TO R1 R2 R3
           MOVE "##" TO D1 D2 D3.
       END PROGRAM L1C35F.
      *>--- test
      *> id: pb5777_unstring_odo_group_receiver_current_extent
      *> rules: [GR-14.9.48.4-11]
      *> accept: [85]
      *>---
      *> §1985:VI.6.27.4 GR13b: with no DELIMITED BY the number of
      *> characters examined is the size of the current receiving
      *> area; §1985:VI.5.8.4 GR3a: a group holding an OCCURS DEPENDING
      *> ON table whose object lies outside it uses only the part given
      *> by that object's value. OH is 2 characters long here, so OH
      *> takes AB and R1 takes CDE, and the pointer ends at 6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5777A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NO2 PIC 9 VALUE 2.
       01 OH.
          05 OY PIC X OCCURS 1 TO 5 TIMES DEPENDING ON NO2.
       01 R1 PIC X(3).
       01 S PIC X(9) VALUE "ABCDEFGHI".
       01 P PIC 99.
       01  P-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           MOVE 1 TO P.
           UNSTRING S INTO OH R1 WITH POINTER P.
           MOVE P TO P-E
           DISPLAY "OH=[" OH "] R1=[" R1 "] P=" P-E.
           EXIT PROGRAM.
       END PROGRAM PB5777A.
      *>--- test
      *> id: pb5777_unstring_odo_national_group_receiver_current_extent
      *> rules: [GR-14.9.48.4-11]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> PB5777 review R1-1: the current extent of a GROUP-USAGE
      *> NATIONAL group holding an OCCURS DEPENDING ON table is counted
      *> in national character positions, not bytes. NG is 2 national
      *> positions here, so NG takes AB and R1 takes CDE, pointer 6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5777N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NO2 PIC 9 VALUE 2.
       01 NG GROUP-USAGE NATIONAL.
          05 NY PIC N OCCURS 1 TO 5 TIMES DEPENDING ON NO2.
       01 R1 PIC N(3).
       01 S PIC N(9) VALUE N"ABCDEFGHI".
       01 P PIC 99.
       PROCEDURE DIVISION.
       P1.
           MOVE 1 TO P.
           UNSTRING S INTO NG R1 WITH POINTER P.
           DISPLAY "NG=[" NG "] R1=[" R1 "] P=" P.
           GOBACK.
       END PROGRAM PB5777N.
      *>--- test
      *> id: phrase_order_overflow
      *> rules: [GR-14.9.48.4-16, FMT-14.9.43.2, GR-14.9.43.4-9]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> ISO 5.2.6.4 — STRING's and UNSTRING's ON OVERFLOW / NOT ON OVERFLOW pair is enclosed in CHOICE
      *> INDICATORS in the printed general format, so BOTH may be written, each at most once, IN ANY ORDER.
      *> This golden pins the REVERSED order (NOT-then-ON) and proves each phrase keeps its own role.
      *> Accepted from 2002: COBOL-85 writes the phrases "in the sequence given in the general formats"
      *> (§1985:IV.2.1), ON before NOT, and ISO/IEC 1989:2002 Annex F.2 item 33 frees the order (kb/Work PB5158).
      *> Regression guard for the defect fixed 2026-07-19 (DEVLOG 927): stringOnOverflow / unstringOnOverflow
      *> admitted only ON-then-NOT, so both statements below were rejected with COBOL0001.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PHORDOVFL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC-A   PIC X(5)  VALUE "HELLO".
       01 SRC-B   PIC X(5)  VALUE "WORLD".
       01 ROOMY   PIC X(20).
       01 TIGHT   PIC X(4).
       01 PART-1  PIC X(4).
       01 PART-2  PIC X(4).
       01 SRC-C   PIC X(9)  VALUE "AB,CD,EFG".
       PROCEDURE DIVISION.
       MAIN.
      *> fits -> NOT ON OVERFLOW branch
           MOVE SPACES TO ROOMY.
           STRING SRC-A DELIMITED BY SIZE
                  SRC-B DELIMITED BY SIZE
               INTO ROOMY
               NOT ON OVERFLOW DISPLAY "STR-NOT"
               ON OVERFLOW DISPLAY "STR-ON"
           END-STRING.
           DISPLAY ROOMY.

      *> does not fit -> ON OVERFLOW branch
           MOVE SPACES TO TIGHT.
           STRING SRC-A DELIMITED BY SIZE
                  SRC-B DELIMITED BY SIZE
               INTO TIGHT
               NOT ON OVERFLOW DISPLAY "STR2-NOT"
               ON OVERFLOW DISPLAY "STR2-ON"
           END-STRING.

      *> "AB,CD,EFG" yields three fields into TWO receivers, so all receiving areas are acted upon while
      *> "EFG" remains unexamined -> ISO 14.9.48 GR15(b) says the OVERFLOW condition exists -> ON branch.
      *> (Pinned deliberately: the reversed phrase order must not change WHICH branch the condition selects.)
           MOVE SPACES TO PART-1.
           MOVE SPACES TO PART-2.
           UNSTRING SRC-C DELIMITED BY ","
               INTO PART-1 PART-2
               NOT ON OVERFLOW DISPLAY "UNS-NOT"
               ON OVERFLOW DISPLAY "UNS-ON"
           END-UNSTRING.
           DISPLAY PART-1.
           DISPLAY PART-2.

           GOBACK.
       END PROGRAM PHORDOVFL.
      *>--- test
      *> id: l1c35_unstring_not_on_overflow
      *> rules: [GR-14.9.48.4-17]
      *> accept: [85, 2002]
      *>---
      *> ISO §2023:14.9.48.4 GR17 — no overflow: ON OVERFLOW ignored, NOT ON
      *>   runs
      *> "If, at the time of execution of an UNSTRING statement, the
      *> conditions described in General rule 15 are not encountered,
      *>   after
      *> completion of the transfer of data according to the other
      *>   general
      *> rules, the ON OVERFLOW phrase, if specified, is ignored and
      *>   control
      *> is transferred to the end of the UNSTRING statement or, if the
      *>   NOT
      *> ON OVERFLOW phrase is specified, to imperative-statement-2. If
      *> control is returned from imperative-statement-2, control is
      *>   then
      *> transferred to the end of the UNSTRING statement."
      *> OK  §2023:14.9.48.4 GR17  (General rules)
      *> Sibling (the overflow branch, V5 only, for contrast):
      *> OK  §2023:14.9.48.4 GR15b "all receiving areas have been acted
      *>   upon,
      *>     and the data item referenced by identifier-1 contains
      *>     characters that have not been examined"
      *> OK  §2023:14.9.48.4 GR16e "The NOT ON OVERFLOW phrase, if
      *>   specified, is
      *>     ignored."
      *> GR13: P = initial value + characters examined; GR14: T =
      *>   initial
      *> value + receivers accessed.
      *> Derivation. S = "AB,CD" (5 chars), R1..R3 PIC XX preset "**".
      *> V1 P=1 T=0 INTO R1 R2: every character examined, both areas
      *>   used,
      *>    nothing left: no overflow -> imperative-statement-2 runs
      *>      AFTER
      *>    the transfer, so it sees P= 6 T=2 R1 "AB" R2 "CD"; then
      *>      control
      *>    reaches the end of the statement: "V1 END".
      *> V2 INTO R1 R2 R3: S is exhausted with R3 unused - not a GR15
      *>    condition -> NOT branch: "V2 NOT [AB][CD][**]", "V2 END".
      *> V3 ON OVERFLOW only, no overflow: the phrase is ignored,
      *>   control
      *>    goes to the end: only "V3 END".
      *> V4 WITH POINTER 5 (= the size of S, so not GR15a): "D" is
      *>    examined into R1, P= 6, no overflow -> "V4 NOT [D ] P= 6".
      *> V5 INTO R1 only: "CD" unexamined -> overflow; ON branch only:
      *>    "V5 OVF", "V5 END" (NOT ignored, GR16e).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C35G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S  PIC X(5) VALUE "AB,CD".
       01 R1 PIC XX.
       01 R2 PIC XX.
       01 R3 PIC XX.
       01 P  PIC 99.
       01 T  PIC 9.
       01  P-E PIC Z9.
       01  T-E PIC X.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           PERFORM PRESET
           UNSTRING S DELIMITED BY "," INTO R1 R2
               WITH POINTER P TALLYING IN T
               ON OVERFLOW DISPLAY "V1 OVF"
               NOT ON OVERFLOW
                   MOVE P TO P-E
                   MOVE T TO T-E
                   DISPLAY "V1 NOT P=" P-E " T=" T-E " [" R1 "][" R2 "]"
           END-UNSTRING
           DISPLAY "V1 END"
           PERFORM PRESET
           UNSTRING S DELIMITED BY "," INTO R1 R2 R3
               ON OVERFLOW DISPLAY "V2 OVF"
               NOT ON OVERFLOW
                   DISPLAY "V2 NOT [" R1 "][" R2 "][" R3 "]"
           END-UNSTRING
           DISPLAY "V2 END"
           PERFORM PRESET
           UNSTRING S DELIMITED BY "," INTO R1 R2
               ON OVERFLOW DISPLAY "V3 OVF"
           END-UNSTRING
           DISPLAY "V3 END"
           PERFORM PRESET
           MOVE 5 TO P
           UNSTRING S DELIMITED BY "," INTO R1 WITH POINTER P
               ON OVERFLOW DISPLAY "V4 OVF"
               NOT ON OVERFLOW
               MOVE P TO P-E
               DISPLAY "V4 NOT [" R1 "] P=" P-E
           END-UNSTRING
           DISPLAY "V4 END"
           PERFORM PRESET
           UNSTRING S DELIMITED BY "," INTO R1
               ON OVERFLOW DISPLAY "V5 OVF"
               NOT ON OVERFLOW DISPLAY "V5 NOT"
           END-UNSTRING
           DISPLAY "V5 END"
           EXIT PROGRAM.
       PRESET.
           MOVE "**" TO R1 R2 R3
           MOVE 1 TO P
           MOVE 0 TO T.
       END PROGRAM L1C35G.
      *>--- test
      *> id: pb1907_unstring_overlap_delimiter
      *> rules: [GR-14.9.48.4-18]
      *> accept: [2002, 2023]
      *> portable: unverified
      *>---
      *> PB1907 -- UNSTRING overlap: identifier-2 (DELIMITED BY) shares
      *> storage with identifier-4 (INTO).
      *> ISO 14.9.48.4 GR18 / Annex A.2 item 61: the result is
      *> undefined; 4.4 2): a run unit that allows it is conforming.
      *> Documented implementor choice (docs/CONFORMANCE.md D-UNS2,
      *> GnuCOBOL 3.2 libcob strings.c: cob_unstring_delimited keeps
      *> the delimiter's storage; cob_unstring_into compares against
      *> it live and sets DELIMITER IN from it AFTER the INTO store):
      *> a delimiter identifier is read from storage for each
      *> receiving area, and DELIMITER IN receives the delimiter
      *> item's content as it stands after that receiver's INTO.
      *> B1 first area: "," found after ";", so ";" -> WS-DLM; WS-D1
      *>   then receives WS-DLM's content, ";".
      *> B1 second area: the delimiter is now ";": "a" -> WS-P2,
      *>   D2 ";".
      *> B1 third area: "b,c" holds no ";": WS-P3 = "b,c". T = 3.
      *> (A snapshot would give D1=[,] P2=[a;b] D2=[,] P3=[c  ].)
      *> The ALL run (GR7: contiguous repeats of the delimiter act as
      *> one occurrence) is consumed AFTER the receiving area's INTO
      *> store and before DELIMITER IN / COUNT IN, against the
      *> sender and delimiter as that store left them (libcob
      *> cob_unstring_into: cob_memcpy into the receiver, then the
      *> repeat loop over the delimiter item's own storage).
      *> B2: DELIMITED BY ALL WS-D3 INTO WS-D3. The first area "a"
      *>   overwrites WS-D3 with "a"; the run after the first ";" is
      *>   then measured against "a", so the second ";" of "a;;b"
      *>   is NOT skipped; the next scan runs with the delimiter "a"
      *>   over ";b;;;;c;", finds none, and WS-Y2 takes it all.
      *>   (Consuming the run before the store would give
      *>   Y2=[b;;;;c;  ].) T = 2.
      *> B3: the run follows the store: "a;aab", ALL WS-D4, first
      *>   INTO WS-D4 makes the delimiter "a", so the "aa" after the
      *>   first ";" IS the run and WS-Z2 starts at "b". POINTER 6.
      *> B4: the INTO store reaches the SENDER: WS-Q2 is the third
      *>   character of WS-REC, so "a" replaces the second ";" of
      *>   "a;;;b;;c;;xx" before the run is measured; the run is
      *>   empty and WS-Y5 takes the "a", WS-Y6 the "b".
      *> B5: a two-character ALL delimiter overwritten by the second
      *>   area: the first "--" is consumed, WS-D6 becomes "b " from
      *>   the second area, so the rest of the run after "b" ("--")
      *>   is NOT skipped and the third scan, for "b ", finds none:
      *>   WS-B6 takes the next six characters "--c---". T = 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1907U2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-S   PIC X(7) VALUE ";,a;b,c".
       01 WS-DLM PIC X    VALUE ",".
       01 WS-D1  PIC X    VALUE "z".
       01 WS-D2  PIC X    VALUE "z".
       01 WS-P2  PIC X(3) VALUE "zzz".
       01 WS-P3  PIC X(3) VALUE "zzz".
       01 WS-T   PIC 99   VALUE 0.
       01 WS-S3  PIC X(10) VALUE "a;;b;;;;c;".
       01 WS-D3  PIC X    VALUE ";".
       01 WS-Y2  PIC X(9) VALUE "zzzzzzzzz".
       01 WS-Y3  PIC X(3) VALUE "zzz".
       01 WS-T3  PIC 99   VALUE 0.
       01 WS-S4  PIC X(5) VALUE "a;aab".
       01 WS-D4  PIC X    VALUE ";".
       01 WS-Z2  PIC X(3) VALUE "zzz".
       01 WS-Z3  PIC X(3) VALUE "zzz".
       01 WS-T4  PIC 99   VALUE 0.
       01 WS-P4  PIC 99   VALUE 1.
       01 WS-REC PIC X(12).
       01 WS-VW REDEFINES WS-REC.
          05 WS-Q1 PIC X(2).
          05 WS-Q2 PIC X(1).
          05 WS-Q3 PIC X(9).
       01 WS-D5  PIC X    VALUE ";".
       01 WS-Y5  PIC X(5) VALUE "zzzzz".
       01 WS-Y6  PIC X(5) VALUE "zzzzz".
       01 WS-T5  PIC 99   VALUE 0.
       01 WS-S6  PIC X(13) VALUE "a--b----c---d".
       01 WS-D6  PIC XX   VALUE "--".
       01 WS-A6  PIC XX   VALUE "zz".
       01 WS-B6  PIC X(6) VALUE "zzzzzz".
       01 WS-C6  PIC X(6) VALUE "zzzzzz".
       01 WS-T6  PIC 99   VALUE 0.
       PROCEDURE DIVISION.
           UNSTRING WS-S DELIMITED BY WS-DLM
               INTO WS-DLM DELIMITER IN WS-D1
                    WS-P2  DELIMITER IN WS-D2
                    WS-P3
               TALLYING IN WS-T
           END-UNSTRING
           DISPLAY "B1 DLM=[" WS-DLM "] D1=[" WS-D1 "] P2=[" WS-P2
               "] D2=[" WS-D2 "] P3=[" WS-P3 "] T=" WS-T
           UNSTRING WS-S3 DELIMITED BY ALL WS-D3
               INTO WS-D3 WS-Y2 WS-Y3 TALLYING IN WS-T3
           END-UNSTRING
           DISPLAY "B2 D3=[" WS-D3 "] Y2=[" WS-Y2 "] Y3=[" WS-Y3
               "] T=" WS-T3
           UNSTRING WS-S4 DELIMITED BY ALL WS-D4
               INTO WS-D4 WS-Z2 WS-Z3
               WITH POINTER WS-P4 TALLYING IN WS-T4
           END-UNSTRING
           DISPLAY "B3 D4=[" WS-D4 "] Z2=[" WS-Z2 "] Z3=[" WS-Z3
               "] T=" WS-T4 " P=" WS-P4
           MOVE "a;;;b;;c;;xx" TO WS-REC
           UNSTRING WS-REC DELIMITED BY ALL WS-D5
               INTO WS-Q2 WS-Y5 WS-Y6 TALLYING IN WS-T5
           END-UNSTRING
           DISPLAY "B4 REC=[" WS-REC "] Y5=[" WS-Y5 "] Y6=[" WS-Y6
               "] T=" WS-T5
           UNSTRING WS-S6 DELIMITED BY ALL WS-D6
               INTO WS-A6 WS-D6 WS-B6 WS-C6 TALLYING IN WS-T6
           END-UNSTRING
           DISPLAY "B5 D6=[" WS-D6 "] A6=[" WS-A6 "] B6=[" WS-B6
               "] C6=[" WS-C6 "] T=" WS-T6
           GOBACK.
       END PROGRAM PB1907U2.
      *>--- test
      *> id: pb1907_unstring_overlap_linkage
      *> rules: [GR-14.9.48.4-18]
      *> accept: [2002, 2023]
      *> portable: unverified
      *>---
      *> PB1907 -- UNSTRING overlap through CALL BY REFERENCE: the
      *> sending and receiving LINKAGE items are one storage area.
      *> ISO 14.9.48.4 GR18 / Annex A.2 item 61: the result is
      *> undefined; 4.4 2): a run unit that allows it is conforming.
      *> Documented implementor choice (docs/CONFORMANCE.md D-UNS1;
      *> GnuCOBOL 3.2 libcob strings.c cob_unstring_into runs in
      *> place): the compiler cannot tell where a LINKAGE item
      *> lives, so every UNSTRING that names one re-reads the
      *> sender before each receiving area.
      *> K1: "AAA" -> LK-R (X11, the whole of WS-REC) space-fills it;
      *>     the second scan finds no "," in the spaces, so WS-B gets
      *>     seven spaces and WS-C is not acted upon, T = 2.
      *>     (A snapshot would give B=BBB, C=CCC, T=03.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1907U5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REC PIC X(11) VALUE "AAA,BBB,CCC".
       01 WS-B   PIC X(7)  VALUE "zzzzzzz".
       01 WS-C   PIC X(3)  VALUE "zzz".
       01 WS-T   PIC 99    VALUE 0.
       PROCEDURE DIVISION.
           CALL "PB1907U5S" USING WS-REC WS-REC WS-B WS-C WS-T
           DISPLAY "K1 REC=[" WS-REC "] B=[" WS-B "] C=[" WS-C
               "] T=" WS-T
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1907U5S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-S   PIC X(11).
       01 LK-R   PIC X(11).
       01 LK-B   PIC X(7).
       01 LK-C   PIC X(3).
       01 LK-T   PIC 99.
       PROCEDURE DIVISION USING LK-S LK-R LK-B LK-C LK-T.
           UNSTRING LK-S DELIMITED BY ","
               INTO LK-R LK-B LK-C TALLYING IN LK-T
           END-UNSTRING
           GOBACK.
       END PROGRAM PB1907U5S.
       END PROGRAM PB1907U5.
      *>--- test
      *> id: pb1907_unstring_overlap_pointer
      *> rules: [GR-14.9.48.4-18]
      *> accept: [2002, 2023]
      *> portable: unverified
      *>---
      *> PB1907 -- UNSTRING overlap: identifier-4 (INTO) or
      *> identifier-6 (COUNT IN) shares storage with identifier-7
      *> (POINTER); identifier-1 (sending) shares storage with
      *> identifier-7 (POINTER) or identifier-8 (TALLYING).
      *> ISO 14.9.48.4 GR18 / Annex A.2 item 61: the result is
      *> undefined; 4.4 2): a run unit that allows it is conforming.
      *> Documented implementor choice (docs/CONFORMANCE.md D-UNS4,
      *> GnuCOBOL 3.2 libcob strings.c: cob_unstring_init reads the
      *> pointer ONCE; cob_unstring_finish stores it LAST): the
      *> pointer's initial value governs the whole scan, stores into
      *> the pointer item during the statement do not move the scan,
      *> and the final pointer value overwrites them. The sending
      *> item sees the POINTER and TALLYING stores only after the
      *> statement, because both are stored at its end.
      *> P1: "9" -> WS-PT (09); the scan continues at 3; PT = 05.
      *> P2: COUNT IN stores 03 into WS-PT; final PT = 07.
      *> E1: WS-GP (3) is WS-G's first byte; scan "b,cd,"; at the end
      *>     the pointer 8 lands in byte 1: G = "8ab,cd,".
      *> E2: WS-KT (1) is WS-K's first byte; 3 areas; KT = 4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1907U4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-S   PIC X(6) VALUE "abc,de".
       01 WS-S2  PIC X(4) VALUE "9,ab".
       01 WS-P1  PIC XXX  VALUE "zzz".
       01 WS-P2  PIC XXX  VALUE "zzz".
       01 WS-P3  PIC XXX  VALUE "zzz".
       01 WS-PT  PIC 99   VALUE 1.
       01 WS-G.
          05 WS-GP  PIC 9    VALUE 3.
          05 WS-G2  PIC X(6) VALUE "ab,cd,".
       01 WS-K.
          05 WS-KT  PIC 9    VALUE 1.
          05 WS-K2  PIC X(5) VALUE ",a,bc".
       01 WS-T   PIC 9    VALUE 0.
       PROCEDURE DIVISION.
           MOVE 1 TO WS-PT
           UNSTRING WS-S2 DELIMITED BY ","
               INTO WS-PT WS-P2
               WITH POINTER WS-PT
           END-UNSTRING
           DISPLAY "P1 P2=[" WS-P2 "] PT=" WS-PT
           MOVE 1 TO WS-PT
           UNSTRING WS-S DELIMITED BY ","
               INTO WS-P1 COUNT IN WS-PT WS-P2
               WITH POINTER WS-PT
           END-UNSTRING
           DISPLAY "P2 P1=[" WS-P1 "] P2=[" WS-P2 "] PT=" WS-PT
           UNSTRING WS-G DELIMITED BY ","
               INTO WS-P1 WS-P2
               WITH POINTER WS-GP
               TALLYING IN WS-T
           END-UNSTRING
           DISPLAY "E1 G=[" WS-G "] P1=[" WS-P1 "] P2=[" WS-P2
               "] T=" WS-T
           UNSTRING WS-K DELIMITED BY ","
               INTO WS-P1 WS-P2 WS-P3
               TALLYING IN WS-KT
           END-UNSTRING
           DISPLAY "E2 K=[" WS-K "] P1=[" WS-P1 "] P2=[" WS-P2
               "] P3=[" WS-P3 "]"
           GOBACK.
       END PROGRAM PB1907U4.
      *>--- test
      *> id: pb1907_unstring_overlap_sender
      *> rules: [GR-14.9.48.4-18]
      *> accept: [2002, 2023]
      *> portable: unverified
      *>---
      *> PB1907 -- UNSTRING overlap: identifier-1 (sending) shares
      *> storage with identifier-4 (INTO) or identifier-6 (COUNT IN).
      *> ISO 14.9.48.4 GR18 / Annex A.2 item 61: the result is
      *> undefined; 4.4 2): a run unit that allows it is conforming.
      *> Documented implementor choice (docs/CONFORMANCE.md D-UNS1,
      *> CLAUDE.md rule 1 -> GnuCOBOL 3.2 libcob strings.c
      *> cob_unstring_into): UNSTRING runs IN PLACE -- each receiving
      *> area is examined in the sending item's storage AS IT IS
      *> after the previous receiver's INTO, DELIMITER IN and
      *> COUNT IN stores; nothing is snapshotted at initiation.
      *> A1: "AAA" -> WS-F2 (X4) makes WS-REC "AAA,AAA CCC"; the
      *>     second scan starts at position 5 and finds no ",", so
      *>     WS-B gets "AAA CCC", WS-C is not acted upon, T = 2.
      *>     (A snapshot would give B=BBB, C=CCC, T=03.)
      *> A2: COUNT IN WS-CNT stores 2 into position 4 of WS-G before
      *>     the second scan, so WS-P2 gets "2" (snapshot: "5").
      *> A3: the receiver WS-V2 is a REDEFINES view of the sender
      *>     WS-A: "AAA" -> WS-V2 makes WS-A "AAA,AAA    ", and the
      *>     second scan finds no "," (snapshot: B=BBB, C=CCC, T=03).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1907U1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REC.
          05 WS-F1 PIC X(4) VALUE "AAA,".
          05 WS-F2 PIC X(4) VALUE "BBB,".
          05 WS-F3 PIC X(3) VALUE "CCC".
       01 WS-B   PIC X(7) VALUE "zzzzzzz".
       01 WS-C   PIC X(3) VALUE "zzz".
       01 WS-T   PIC 99   VALUE 0.
       01 WS-G.
          05 WS-G1  PIC X(3) VALUE "ab,".
          05 WS-CNT PIC 9    VALUE 5.
          05 WS-G2  PIC X(3) VALUE ",cd".
       01 WS-P1  PIC XX   VALUE "zz".
       01 WS-P2  PIC XX   VALUE "zz".
       01 WS-P3  PIC XX   VALUE "zz".
       01 WS-A   PIC X(11) VALUE "AAA,BBB,CCC".
       01 WS-V REDEFINES WS-A.
          05 WS-V1 PIC X(4).
          05 WS-V2 PIC X(7).
       01 WS-B3  PIC X(7) VALUE "zzzzzzz".
       01 WS-C3  PIC X(3) VALUE "zzz".
       01 WS-T3  PIC 99   VALUE 0.
       PROCEDURE DIVISION.
           UNSTRING WS-REC DELIMITED BY ","
               INTO WS-F2 WS-B WS-C TALLYING IN WS-T
           END-UNSTRING
           DISPLAY "A1 REC=[" WS-REC "] B=[" WS-B "] C=[" WS-C
               "] T=" WS-T
           UNSTRING WS-G DELIMITED BY ","
               INTO WS-P1 COUNT IN WS-CNT WS-P2 WS-P3
           END-UNSTRING
           DISPLAY "A2 G=[" WS-G "] P1=[" WS-P1 "] P2=[" WS-P2
               "] P3=[" WS-P3 "]"
           UNSTRING WS-A DELIMITED BY ","
               INTO WS-V2 WS-B3 WS-C3 TALLYING IN WS-T3
           END-UNSTRING
           DISPLAY "A3 A=[" WS-A "] B=[" WS-B3 "] C=[" WS-C3
               "] T=" WS-T3
           GOBACK.
       END PROGRAM PB1907U1.
      *>--- test
      *> id: pb1907_unstring_overlap_tallying
      *> rules: [GR-14.9.48.4-18]
      *> accept: [2002, 2023]
      *> portable: unverified
      *>---
      *> PB1907 -- UNSTRING overlap: identifier-4 (INTO) or
      *> identifier-6 (COUNT IN) shares storage with identifier-8
      *> (TALLYING), and identifier-7 (POINTER) with identifier-8.
      *> ISO 14.9.48.4 GR18 / Annex A.2 item 61: the result is
      *> undefined; 4.4 2): a run unit that allows it is conforming.
      *> Documented implementor choice (docs/CONFORMANCE.md D-UNS3,
      *> GnuCOBOL 3.2 libcob strings.c cob_unstring_tallying then
      *> cob_unstring_finish, emitted in that order by cobc typeck.c
      *> cb_emit_unstring): after the last receiving area the number
      *> of areas acted upon is ADDED to the TALLYING item's content
      *> at that moment, and THEN the POINTER item is stored.
      *> C1: COUNT IN stores 3 into WS-T, then 2 areas are added: 05.
      *> C2: INTO stores 7 into WS-T, then 2 areas are added: 09.
      *> D1: WS-PT starts 1; tally 1 + 2 = 3 is stored, then the
      *>     pointer (1 + 6 examined) = 7 overwrites it: 07.
      *> (A start-value tally gives C1 02, C2 02, D1 03.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1907U3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-S   PIC X(6) VALUE "abc,de".
       01 WS-S2  PIC X(3) VALUE "7,x".
       01 WS-P1  PIC XXX  VALUE "zzz".
       01 WS-P2  PIC XXX  VALUE "zzz".
       01 WS-T   PIC 99   VALUE 0.
       01 WS-PT  PIC 99   VALUE 1.
       PROCEDURE DIVISION.
           MOVE 0 TO WS-T
           UNSTRING WS-S DELIMITED BY ","
               INTO WS-P1 COUNT IN WS-T WS-P2
               TALLYING IN WS-T
           END-UNSTRING
           DISPLAY "C1 P1=[" WS-P1 "] P2=[" WS-P2 "] T=" WS-T
           MOVE 0 TO WS-T
           UNSTRING WS-S2 DELIMITED BY ","
               INTO WS-T WS-P2
               TALLYING IN WS-T
           END-UNSTRING
           DISPLAY "C2 P2=[" WS-P2 "] T=" WS-T
           MOVE 1 TO WS-PT
           UNSTRING WS-S DELIMITED BY ","
               INTO WS-P1 WS-P2
               WITH POINTER WS-PT
               TALLYING IN WS-PT
           END-UNSTRING
           DISPLAY "D1 P1=[" WS-P1 "] P2=[" WS-P2 "] PT=" WS-PT
           GOBACK.
       END PROGRAM PB1907U3.
      *>--- test
      *> id: pb5816_unstring_zero_length_sender_terminates_2023
      *> rules: [GR-14.9.48.4-2]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5816 - §2002:14.8.44.3 GR2: "If the data item referenced by identifier-1 is a zero-length item, execution of the
      *> UNSTRING statement terminates immediately" (§2023:14.9.48.4 GR2 the same), ahead of GR15a's overflow test, so legs A and
      *> C run neither ON OVERFLOW nor NOT ON OVERFLOW and leave WX and the pointer untouched. Leg B (WC = 1, pointer 2
      *> past the size 1) is the overflow of GR15a. The COBOL-85 twin of this program is pb5816_unstring_zero_length_sender_overflow.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5816C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WX PIC X(3) VALUE "QQQ".
       01 WP PIC 99 VALUE 1.
       01 WC PIC 9 VALUE 0.
       01 OG.
          05 OE PIC X OCCURS 0 TO 8 DEPENDING ON WC.
       PROCEDURE DIVISION.
       P0.
           UNSTRING OG INTO WX WITH POINTER WP
               ON OVERFLOW DISPLAY "A OVERFLOW"
               NOT ON OVERFLOW DISPLAY "A NO OVERFLOW"
           END-UNSTRING.
           DISPLAY "A X=[" WX "] P=" WP.
           UNSTRING OG INTO WX
               ON OVERFLOW DISPLAY "C OVERFLOW"
               NOT ON OVERFLOW DISPLAY "C NO OVERFLOW"
           END-UNSTRING.
           DISPLAY "C X=[" WX "]".
           MOVE 1 TO WC. MOVE "Z" TO OE (1). MOVE 2 TO WP.
           UNSTRING OG INTO WX WITH POINTER WP
               ON OVERFLOW DISPLAY "B OVERFLOW"
               NOT ON OVERFLOW DISPLAY "B NO OVERFLOW"
           END-UNSTRING.
           DISPLAY "B X=[" WX "] P=" WP.
           GOBACK.
       END PROGRAM PB5816C.
