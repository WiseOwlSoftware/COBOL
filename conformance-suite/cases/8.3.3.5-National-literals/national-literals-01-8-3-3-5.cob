      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1c19-national-hex-literal-not-alphanumeric
      *> rules: [GR-8.3.3.5.4-2]
      *> portable: unverified
      *>---
      *> ISO §2023:8.3.3.5.4 GR2 — a hex-national literal (format 2) is class
      *>   national
      *> "National literals are of the class and category national"
      *> OK  §2023:8.3.3.5.4 GR2  (General rules)
      *> 15.66.3 1) NATIONAL-OF: "Argument-1 shall be of class
      *>   alphabetic or
      *> class alphanumeric."  OK  §2023:15.66.3 AR1  (Argument rules)
      *> NATIONAL-OF(X"4142") is valid (hexadecimal alphanumeric
      *>   literal).
      *> NATIONAL-OF(NX"00410042") names a class-national argument (GR2
      *>   is for
      *> ALL FORMATS), so the source shall be rejected.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C19J.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WN PIC N(2).
       PROCEDURE DIVISION.
           MOVE FUNCTION NATIONAL-OF(X"4142") TO WN
           MOVE FUNCTION NATIONAL-OF(NX"00410042") TO WN
           STOP RUN.
      *>--- test
      *> id: l1c19-national-literal-not-alphanumeric
      *> rules: [GR-8.3.3.5.4-2]
      *> portable: unverified
      *>---
      *> ISO §2023:8.3.3.5.4 GR2 — a national literal (format 1) is class
      *>   national
      *> "National literals are of the class and category national"
      *> OK  §2023:8.3.3.5.4 GR2  (General rules)
      *> 15.66.3 1) NATIONAL-OF: "Argument-1 shall be of class
      *>   alphabetic or
      *> class alphanumeric."  OK  §2023:15.66.3 AR1  (Argument rules)
      *> NATIONAL-OF("AB") is valid (alphanumeric literal).
      *>   NATIONAL-OF(N"AB")
      *> names a class-national argument, so the source shall be
      *>   rejected.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C19I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WN PIC N(2).
       PROCEDURE DIVISION.
           MOVE FUNCTION NATIONAL-OF("AB") TO WN
           MOVE FUNCTION NATIONAL-OF(N"AB") TO WN
           STOP RUN.
      *>--- test
      *> id: l1c12_hex_national_no_character
      *> rules: [GR-8.3.3.5.4-5, DOC-A.1-97, DOC-A.1-98]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:8.3.3.5.4 GR5 — hex national literal: the DOCUMENTED
      *>   no-corresponding-character result
      *> "The implementor defines the result of specifying a
      *>   hex-character-sequence-1 for which no
      *> corresponding character in that coded character set exists."
      *>   cite.py --check 8.3.3.5.4 "The implementor defines the result
      *>     of specifying a
      *>     hex-character-sequence-1 for which no corresponding
      *>       character in that coded character set
      *>     exists."  -> OK  §2023:8.3.3.5.4 GR5  (General rules)
      *> SR5 (four digits per national character is the implementor's
      *>   choice, CONFORMANCE DOC-A.1-122):
      *>   cite.py --check 8.3.3.5.3 "Each hex-character-sequence-1
      *>     shall consist of the number of
      *>     hexadecimal digits that the implementor has specified as
      *>       the number of hexadecimal digits that
      *>     map to a national character."  -> OK  §2023:8.3.3.5.3 SR5
      *>       (Syntax rules)
      *> ORD (§2023:15.70.4 RV2: "the ordinal position of argument-1 in the
      *>   current national program collating
      *> sequence"  -> cite.py OK  §2023:15.70.4 RV2
      *> THE DOCUMENTED CHOICE (docs/CONFORMANCE.md row DOC-A.1-97): "A
      *>   group that is not a character on
      *> its own, such as a surrogate half D800-DFFF or a noncharacter
      *>   such as FFFE or FFFF, is stored
      *> unchanged, as one character position, with no diagnostic and no
      *>   exception condition. ...
      *> FUNCTION LENGTH(NX"D800") is 1, FUNCTION ORD gives the code
      *>   plus 1 (55297 for D800, 65536 for
      *> FFFF), and comparison uses the code unit's value. Two groups
      *>   that form a valid surrogate pair
      *> stay two character positions. On DISPLAY to a UTF-8 device, an
      *>   unpaired surrogate is written as
      *> U+FFFD."
      *> DERIVATION OF THE EXPECTED OUTPUT:
      *>   LENGTH(NX"D800") is one position; the valid pair NX"D800DC00"
      *>     is two  => LEN:1 2
      *>   ORD of D800, FFFF, 0041 held in WS-N: code + 1
      *>     => ORD:55297 65536 00066
      *>   ORD of the pair's halves in WS-P: D800 -> 55297, DC00 ->
      *>     56321        => ORD:55297 56321
      *>   WS-N(2:1) (the stored FFFF) vs NX"D800" compares code
      *>     units, FFFF > D800  => GT
      *>   (the subject is a data item: §2023:8.8.4.2.1 "A relation
      *>     condition shall contain at least one reference to an
      *>     operand that is not a literal" -> cite.py OK
      *>     §2023:8.8.4.2.1 GR13)
      *>   DISPLAY of WS-L, the unpaired low surrogate DC00, writes
      *>     U+FFFD       => [�] (the replacement
      *>   character, UTF-8 EF BF BD, between the brackets)
      *>   with every EC checked, none of these literals raises a
      *>     condition     => NO-EC
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C12M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-N    PIC N(3) VALUE NX"D800FFFF0041".
       01  WS-P    PIC N(2).
       01  WS-L    PIC N(1) VALUE NX"DC00".
       01  O1      PIC 9(5).
       01  O2      PIC 9(5).
       01  O3      PIC 9(5).
       01  L1      PIC 9.
       01  L2      PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE NX"D800DC00" TO WS-P.
           MOVE FUNCTION LENGTH(NX"D800") TO L1.
           MOVE FUNCTION LENGTH(NX"D800DC00") TO L2.
           DISPLAY "LEN:" L1 " " L2.
           MOVE FUNCTION ORD(WS-N(1:1)) TO O1.
           MOVE FUNCTION ORD(WS-N(2:1)) TO O2.
           MOVE FUNCTION ORD(WS-N(3:1)) TO O3.
           DISPLAY "ORD:" O1 " " O2 " " O3.
           MOVE FUNCTION ORD(WS-P(1:1)) TO O1.
           MOVE FUNCTION ORD(WS-P(2:1)) TO O2.
           DISPLAY "ORD:" O1 " " O2.
           IF WS-N(2:1) > NX"D800"
               DISPLAY "GT"
           ELSE
               DISPLAY "NOT-GT"
           END-IF.
           DISPLAY "[" WS-L "]".
           IF FUNCTION EXCEPTION-STATUS = SPACES
               DISPLAY "NO-EC"
           ELSE
               DISPLAY "EC:" FUNCTION EXCEPTION-STATUS
           END-IF.
           GOBACK.
       END PROGRAM L1C12M.
      *>--- test
      *> id: l1c19_national_literal_quotes_class
      *> rules: [SR-8.3.3.5.3-3, GR-8.3.3.5.4-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:8.3.3.5.3 SR3 — doubled quotation symbol in a national
      *>   literal
      *> Also pins §2023:8.3.3.5.4 GR2 (class and category national, both
      *>   formats).
      *> SR3: "Two contiguous quotation symbol characters matching the
      *>   quotation
      *> symbol used in the opening delimiter represent a single
      *>   occurrence of
      *> that quotation symbol character in the content of the literal."
      *> OK  §2023:8.3.3.5.3 SR3  (Syntax rules)
      *> GR2: "National literals are of the class and category national"
      *> OK  §2023:8.3.3.5.4 GR2  (General rules)
      *> 15.26.3 1) DISPLAY-OF: "Argument-1 shall be of class national."
      *> 15.26.4 r1/r4: each national character converts to its
      *>   alphanumeric
      *> character; the length is the number of characters.
      *> Derivation (DISPLAY-OF result and FUNCTION LENGTH, in
      *>   characters):
      *>  Q1 N"A""B": "" matches the opening quote -> one "   A"B  3
      *>  Q2 N'A''B': '' matches the opening apostrophe      A'B  3
      *>  Q3 N'A"B' : " does not match ' - ordinary content  A"B  3
      *>  Q4 N"A''B": '' does not match " - both kept        A''B 4
      *>  Q5 N"""" : one " - content is one quotation mark  "    1
      *>  V1 VALUE N'a''b' in PIC N(3)                       a'b  3
      *>  X1 NX"00410042" is format 2 (4 hex digits per national
      *>     character, docs/CONFORMANCE.md DOC-A.1-122) = N"AB";
      *>     DISPLAY-OF accepts it only because it is class national
      *>     (GR2 applies to ALL FORMATS)                        AB   2
      *>  CAT a national literal MOVEd to a PIC N item (national to
      *>     national elementary move) compares equal: Y
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C19H.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V1 PIC N(3) VALUE N'a''b'.
       01 WN PIC N(2).
       01 L PIC 9.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(N"A""B") TO L
           DISPLAY "Q1=" FUNCTION DISPLAY-OF(N"A""B") " " L
           MOVE FUNCTION LENGTH(N'A''B') TO L
           DISPLAY "Q2=" FUNCTION DISPLAY-OF(N'A''B') " " L
           MOVE FUNCTION LENGTH(N'A"B') TO L
           DISPLAY "Q3=" FUNCTION DISPLAY-OF(N'A"B') " " L
           MOVE FUNCTION LENGTH(N"A''B") TO L
           DISPLAY "Q4=" FUNCTION DISPLAY-OF(N"A''B") " " L
           MOVE FUNCTION LENGTH(N"""") TO L
           DISPLAY "Q5=" FUNCTION DISPLAY-OF(N"""") " " L
           MOVE FUNCTION LENGTH(V1) TO L
           DISPLAY "V1=" FUNCTION DISPLAY-OF(V1) " " L
           MOVE FUNCTION LENGTH(NX"00410042") TO L
           DISPLAY "X1=" FUNCTION DISPLAY-OF(NX"00410042") " " L
           MOVE NX"00410042" TO WN
           IF WN = N"AB"
               DISPLAY "CAT=Y"
           ELSE
               DISPLAY "CAT=N"
           END-IF
           GOBACK.
       END PROGRAM L1C19H.
      *>--- test
      *> id: w73a-hex-national-literal-non-hex-digit
      *> rules: [SR-8.3.3.5.3-4]
      *> portable: unverified
      *>---
      *> kb/Work PB1441 - ISO 8.3.3.5.3 SR4: "Hex-character-sequence-1
      *>  shall be composed of hexadecimal digits". NX" is a
      *>  three-character opening delimiter (8.3.5 rule 5). Before the
      *>  fix NX"00G1" re-lexed as the data-name NX followed by "00G1",
      *>  so MAX(NX"00G1") took the item NX and printed [ZZZZ] with no
      *>  diagnostic. COBOL2630.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGW73ANX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY. FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NX PIC X(4) VALUE "ZZZZ".
       01 NA PIC N(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION MAX(NX"00G1") TO NA.
           DISPLAY "[" NA "]".
           STOP RUN.
