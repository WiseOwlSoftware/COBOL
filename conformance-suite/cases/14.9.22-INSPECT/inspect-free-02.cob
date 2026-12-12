*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1124_inspect_leading_anchor_at_first_eligible_cycle
*> rules: [GR-14.9.22.4-8, GR-14.9.22.4-12, GR-14.9.22.4-17]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB1124 - ISO 14.9.22.4 GR12 b) / GR17 c): the first LEADING
      *>   occurrence must be "at the point where comparison began in the
      *>   first comparison cycle in which literal-1 was eligible to
      *>   participate" - the FIRST CYCLE in the operand's region, whichever
      *>   operand that cycle matches.
      *> cite.py --check 14.9.22.4 "If the LEADING phrase is specified"
      *>   -> OK  14.9.22.4 12)
      *> Derivation (each string; ALL 'X' / ALL 'A' is an EARLIER operand):
      *>   T1 XAAB: cycle 1 (position 1) matches ALL 'X', so LEADING 'A'
      *>      had its first eligible cycle there and 'A' is not at that
      *>      point: NX=01 NA=00.
      *>   T2 REPLACING ALL 'X' BY 'Y' LEADING 'A' BY 'Z' on XAAB: the same
      *>      cycle, so LEADING replaces nothing: YAAB.
      *>   T3 ABBC: ALL 'A' takes position 1, LEADING 'B' had its first
      *>      cycle there: C1=01 C2=00. T4 REPLACING: aBBC.
      *>   T5 AAXA LEADING 'A': the run AA is leading, the last A is not: 02.
      *>   T6 XAAB LEADING 'A' AFTER 'X': the region starts at position 2, so
      *>      the first eligible cycle is there and the run AA counts: 02.
      *>   T7 AAXA REPLACING LEADING 'A' BY 'Z': ZZXA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1124.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S1 PIC X(4).
       01 NX PIC 99.
       01 NA PIC 99.
       PROCEDURE DIVISION.
           MOVE 0 TO NX NA
           MOVE "XAAB" TO S1
           INSPECT S1 TALLYING NX FOR ALL "X" NA FOR LEADING "A"
           DISPLAY "T1 " NX " " NA
           MOVE "XAAB" TO S1
           INSPECT S1 REPLACING ALL "X" BY "Y" LEADING "A" BY "Z"
           DISPLAY "T2 " S1
           MOVE 0 TO NX NA
           MOVE "ABBC" TO S1
           INSPECT S1 TALLYING NX FOR ALL "A" NA FOR LEADING "B"
           DISPLAY "T3 " NX " " NA
           MOVE "ABBC" TO S1
           INSPECT S1 REPLACING ALL "A" BY "a" LEADING "B" BY "b"
           DISPLAY "T4 " S1
           MOVE 0 TO NA
           MOVE "AAXA" TO S1
           INSPECT S1 TALLYING NA FOR LEADING "A"
           DISPLAY "T5 " NA
           MOVE 0 TO NA
           MOVE "XAAB" TO S1
           INSPECT S1 TALLYING NA FOR LEADING "A" AFTER INITIAL "X"
           DISPLAY "T6 " NA
           MOVE "AAXA" TO S1
           INSPECT S1 REPLACING LEADING "A" BY "Z"
           DISPLAY "T7 " S1
           GOBACK.
END PROGRAM PB1124.
*>--- test
*> id: pb5922-inspect-function-usage-2002
*> rules: [SR-14.9.22.3-1]
*> portable: unverified
*>---
*> kb/Work PB5922 - a diagnostic at --std 2002 cites the rule of 2002. INSPECT refuses an integer function-identifier because the
*> function-type rule gives an integer function no usage: §2002:15.1 GR5: "An integer function has an operational sign and no digits to the right of the decimal point."
*>   cite.py: OK  §2002:15.1 GR5
*> The COBOL1626 message names the function-type rule of 2002 (and the numeric-function and index-function items beside it),
*> never the 2023 number.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5922I02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 7.
       01 R PIC X(4).
       01 K PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           INSPECT FUNCTION INTEGER(N) TALLYING K FOR ALL "A"
           STOP RUN.
*>--- test
*> id: pb5922-inspect-function-usage-2014
*> rules: [SR-14.9.22.3-1]
*> portable: unverified
*>---
*> kb/Work PB5922 - a diagnostic at --std 2014 cites the rule of 2014. INSPECT refuses an integer function-identifier because the
*> function-type rule gives an integer function no usage: §2014:15.2 item 5: "An integer function has an operational sign and no digits to the right of the decimal point."
*>   cite.py: OK  §2014:15.2 item 5
*> The COBOL1626 message names the function-type rule of 2014 (and the numeric-function and index-function items beside it),
*> never the 2023 number.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5922I14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 7.
       01 R PIC X(4).
       01 K PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           INSPECT FUNCTION INTEGER(N) TALLYING K FOR ALL "A"
           STOP RUN.
*>--- test
*> id: pb856-inspect-identifier1-bit-group
*> rules: [SR-14.9.22.3-1]
*> portable: unverified
*>---
*> kb/Work PB856 — ISO 14.9.22.3 SR1: "Identifier-1 shall reference either an alphanumeric or national group
*> item or an elementary item described implicitly or explicitly as usage display or national." The group arm
*> names TWO kinds of group item; the binder used to admit ANY group, so a GROUP-USAGE BIT group (13.18.29.4
*> GR1; a bit group item, not an alphanumeric one, by 3.11) passed. SR1 and SR2 now read one shared elementary predicate and SR1's group arm asks
*> the one group-kind classifier. GROUP-USAGE BIT is COBOL-2002, so 85 refuses the clause itself instead.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB856NBG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G GROUP-USAGE BIT.
          05 B1 PIC 1(4) VALUE B"1010".
       01 CT PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           INSPECT G TALLYING CT FOR ALL B"1"
           STOP RUN.
*>--- test
*> id: pb3665_inspect_omitted_keyword_function_controls
*> rules: [SR-14.9.22.3-1, SR-14.9.22.3-2]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
*> kb/Work PB3665 (review round 1) - THE POSITIVE CONTROL for pb3665-inspect-identifier1-* and
*> pb3665-inspect-omitted-keyword-*. ISO 15.2 1): "Alphanumeric functions have an implicit usage display", so an
*> alphanumeric function-identifier satisfies 14.9.22.3 SR1 (identifier-1) and SR2 (identifier-3 ... identifier-n),
*> and 8.4.3.2.3 SR2 lets the word FUNCTION be left out under REPOSITORY FUNCTION ALL INTRINSIC:
*>   M1 identifier-1 = FUNCTION UPPER-CASE(S), S = "abBcb": the examined string is "ABBCB", three "B": T = 3.
*>   M2 TALLYING FOR ALL UPPER-CASE("b") (keyword omitted): S holds one "B": T2 = 1.
*>   M3 REPLACING ALL UPPER-CASE("b") BY LOWER-CASE("X") (keyword omitted): the one "B" becomes "x":
*>      S = "abxcb".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3665OC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY. FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(5) VALUE "abBcb".
       01 T PIC 9(4) VALUE 0.
       01 T2 PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           INSPECT FUNCTION UPPER-CASE(S) TALLYING T FOR ALL "B"
           DISPLAY "M1 [" T "]"
           INSPECT S TALLYING T2 FOR ALL UPPER-CASE("b")
           DISPLAY "M2 [" T2 "]"
           INSPECT S REPLACING ALL UPPER-CASE("b") BY LOWER-CASE("X")
           DISPLAY "M3 [" S "]"
           GOBACK.
END PROGRAM PB3665OC.
*>--- test
*> id: pb856_inspect_national_identifier_operands
*> rules: [SR-14.9.22.3-1, SR-14.9.22.3-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB856 — ISO 14.9.22.3 SR2: "Identifier-3, ... , identifier-n shall reference an elementary item
      *> described implicitly or explicitly as usage display or national." The NATIONAL half of the rule was never
      *> written: a national identifier operand drew COBOL0847 quoting the rule that admits it. Every operand
      *> position reads the one predicate now, and each is exercised with a national identifier (SR4 keeps the
      *> whole operand set national, so identifier-1 is national too). Expected values by 14.9.22.4:
      *>   TALLYING FOR ALL NA over "ABABA"                  -> 3   (GR12 a: one per match)
      *>   TALLYING FOR CHARACTERS BEFORE INITIAL NB         -> 1   (GR8 e, bounded by BEFORE: only "A")
      *>   REPLACING ALL NA BY NB                            -> BBBBB
      *>   CONVERTING NA TO NZ                               -> ZBZBZ
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB856POS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NS PIC N(5) VALUE N"ABABA".
       01 NR PIC N(5) VALUE N"ABABA".
       01 NC PIC N(5) VALUE N"ABABA".
       01 NA PIC N(1) VALUE N"A".
       01 NB PIC N(1) VALUE N"B".
       01 NZ PIC N(1) VALUE N"Z".
       01 CT PIC 9(3) VALUE 0.
       01 CB PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           INSPECT NS TALLYING CT FOR ALL NA
           INSPECT NS TALLYING CB FOR CHARACTERS BEFORE INITIAL NB
           INSPECT NR REPLACING ALL NA BY NB
           INSPECT NC CONVERTING NA TO NZ
           DISPLAY "CT=" CT " CB=" CB
           DISPLAY "NR=[" NR "] NC=[" NC "]"
           GOBACK.
END PROGRAM PB856POS.
*>--- test
*> id: pb3665-inspect-integer-function-operand
*> rules: [SR-14.9.22.3-2]
*> portable: unverified
*>---
*> kb/Work PB3665 - ISO 14.9.22.3 SR2: "Identifier-3, ..., identifier-n shall reference an elementary item
*> described implicitly or explicitly as usage display or national." The TALLYING FOR operand is one of them; a
*> function-identifier is the data item its 15.2 type describes (8.4.3.2.1), and 15.2 5) states no usage for an
*> integer function, so FUNCTION INTEGER(N) is not described as usage display or national. The statement
*> compiled clean and examined the digits of the value. STRING SR1 is the same sentence (pb3665-string-*).
*> Unchanged at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3665II.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 7.
       01 S PIC X(8) VALUE "ab7cd7ef".
       01 T PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           INSPECT S TALLYING T FOR ALL FUNCTION INTEGER(N)
           STOP RUN.
*>--- test
*> id: pb3665-inspect-length-function-operand
*> rules: [SR-14.9.22.3-2]
*> portable: unverified
*>---
*> kb/Work PB3665 - the folded FUNCTION LENGTH in an INSPECT REPLACING BY position. It is a function-identifier
*> (8.4.3.2.1) of an integer function, to which 15.2 5) gives no usage, so ISO 14.9.22.3 SR2 refuses it as it
*> refuses FUNCTION INTEGER (pb3665-inspect-integer-function-operand); the fold must not change the answer.
*> Unchanged at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3665IL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 G-A PIC X(3).
          05 G-B PIC X(4).
       01 S PIC X(8) VALUE "ab7cd7ef".
       PROCEDURE DIVISION.
       MAIN.
           INSPECT S REPLACING ALL "7" BY FUNCTION LENGTH(G)
           STOP RUN.
*>--- test
*> id: pb3665-inspect-omitted-keyword-integer-function-operand
*> rules: [SR-14.9.22.3-2]
*> portable: unverified
*>---
*> kb/Work PB3665 (review round 1, R1-2) - 8.4.3.2.3 SR2 makes the keyword-omitted INTEGER(N) (REPOSITORY
*> FUNCTION ALL INTRINSIC) and FUNCTION INTEGER(N) ONE function-identifier, so ISO 14.9.22.3 SR2 refuses it at
*> an identifier-3 ... identifier-n position exactly as it refuses the written form
*> (pb3665-inspect-integer-function-operand): 15.2 5) gives an integer function no usage. The operand used to
*> resolve as a data name and be refused as undefined (COBOL1639) whatever the function.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3665OI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY. FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 7.
       01 S PIC X(8) VALUE "ab7cd7ef".
       01 T PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           INSPECT S TALLYING T FOR ALL INTEGER(N)
           STOP RUN.
*>--- test
*> id: pb856-inspect-operand-binary-usage
*> rules: [SR-14.9.22.3-2]
*> portable: unverified
*>---
*> kb/Work PB856 — the refusing half of ISO 14.9.22.3 SR2: "Identifier-3, ... , identifier-n shall reference an
*> elementary item described implicitly or explicitly as usage display or national." PB856 wrote the rule's
*> NATIONAL half, which had been missing; the rule still refuses every other usage, here a BINARY item as the
*> TALLYING FOR operand. Unchanged at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB856NBU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(5) VALUE "ABABA".
       01 B PIC 9(4) USAGE BINARY VALUE 1.
       01 CT PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           INSPECT S TALLYING CT FOR ALL B
           STOP RUN.
*>--- test
*> id: pb1029-inspect-numeric-literal
*> rules: [SR-14.9.22.3-3]
*> portable: unverified
*>---
      *> kb/Work PB1029 - ISO 14.9.22.3 SR3: "Each literal shall be an alphanumeric, boolean, or
      *> national literal." A numeric literal as the TALLYING FOR ALL operand was bound as an operand
      *> error node WITHOUT a diagnostic: the program compiled clean and aborted the run unit when the
      *> INSPECT was reached. Expected: COBOL1757 (statement-operand-rule) at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1029NIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(10) VALUE "A1A1".
       01 WS-N PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
           INSPECT WS-A TALLYING WS-N FOR ALL 1
           DISPLAY WS-N
           STOP RUN.
*>--- test
*> id: pb1127-inspect-boolean-figurative-not-zero
*> rules: [SR-14.9.22.3-3]
*> portable: unverified
*>---
      *> kb/Work PB1127 - ISO 14.9.22.3 SR3 (cite.py --check 14.9.22.3 "only the figurative constant ZERO may be specified" -> OK 3):
      *> "when identifier-1 is of class boolean, the figurative constant is of class boolean and only the
      *> figurative constant ZERO may be specified". HIGH-VALUE over a boolean identifier-1 compiled clean and
      *> ran. Expected: COBOL1757 (statement-operand-rule) at every edition that has boolean items.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB1127BF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 1(4) VALUE B"0101".
       01 N PIC 99 VALUE 0.
       PROCEDURE DIVISION.
           INSPECT B TALLYING N FOR ALL HIGH-VALUE
           DISPLAY N
           STOP RUN.
