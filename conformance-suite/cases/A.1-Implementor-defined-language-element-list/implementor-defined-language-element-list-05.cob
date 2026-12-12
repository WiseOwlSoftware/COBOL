      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1_returned_value_length_limit
      *> rules: [DOC-A.1-93]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO 15.4 Returned values - the implementor's maximum length for
      *> a returned value (Annex A.1 item 93; docs/CONFORMANCE.md row
      *> DOC-A.1-93). 15.4: "The evaluation of a function produces a
      *> returned value in a temporary elementary data item. If the
      *> length of the returned value exceeds the maximum length
      *> specified by the implementor for a returned value, an
      *> EC-ARGUMENT-FUNCTION exception condition is set to exist."
      *>
      *> THE DETERMINATION (kb/Work PB2631). The maximum is the
      *> carrier's own ceiling, 1,073,741,791 character positions - the
      *> same number row DOC-A.1-62 documents for a dynamic-length item.
      *> The standard leaves the number to the implementor, so the
      *> owner's rule-1 precedence takes GnuCOBOL's answer, and GnuCOBOL
      *> 3.2 returns a 10,000-position UPPER-CASE, REVERSE, CONCAT and
      *> SUBSTITUTE whole. It is NOT the 8,191-position literal maximum
      *> (8.3.3.4.3 SR1), which bounds what source text can write; a
      *> returned value is sized by run-time data. The over-maximum leg,
      *> where the raise and the zero-length result happen, is in the
      *> sibling golden l1_returned_value_limit_boolean_repro, the one
      *> function whose length a program can name directly without
      *> building the value.
      *>
      *> BASECONVERT is the function whose returned length grows past
      *> its argument: 15.12.4 r1 returns "an integer value expressed in
      *> the base specified by argument-3", and 15.12.3 r3
      *> makes an input legal only while "neither it nor the returned
      *> value would exceed that defined by the implementor for a data
      *> item".
      *> B8191  "7" followed by 2 047 "F" is 3 + 8 188 = 8 191 binary
      *>        digits, all ones: the INSPECT count IS the returned
      *>        length.
      *> B8192  2 048 "F" is 8 192 binary digits, one past the literal
      *>        maximum and far inside the returned-value maximum, so it
      *>        converts whole: 8 192 ones. The receiver is pre-filled
      *>        with "*" first so the count cannot be a leftover.
      *> UC     UPPER-CASE of a 10 000-position item (15.97.4 r5: the
      *>        same length as argument-1 under a one-to-one case
      *>        correspondence) is 10 000 positions.
      *> CC     CONCAT of two 5 000-position items (15.18.4 r1: all of
      *>        the characters) is 10 000 positions.
      *> SB     SUBSTITUTE doubling each of 5 000 "b" (15.87.4 r2) is
      *>        10 000 positions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1RVLIM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-OK  PIC X(2048).
       01 W-OVR PIC X(2048).
       01 W-OUT PIC X(8192).
       01 W-CNT PIC 9(5).
       01 W-BIG PIC X(10000) VALUE ALL "a".
       01 W-HLF PIC X(5000) VALUE ALL "b".
       01 W-LEN PIC 9(5).
       PROCEDURE DIVISION.
       MAIN.
           MOVE ALL "F" TO W-OK
           MOVE "7" TO W-OK(1:1)
           MOVE ALL "F" TO W-OVR
           MOVE FUNCTION BASECONVERT(W-OK, 16, 2) TO W-OUT
           MOVE ZERO TO W-CNT
           INSPECT W-OUT TALLYING W-CNT FOR ALL "1"
           DISPLAY "B8191=" W-CNT
           DISPLAY "B8191HEAD=[" W-OUT(1:4) "]"
           MOVE ALL "*" TO W-OUT
           MOVE FUNCTION BASECONVERT(W-OVR, 16, 2) TO W-OUT
           MOVE ZERO TO W-CNT
           INSPECT W-OUT TALLYING W-CNT FOR ALL "1"
           DISPLAY "B8192=" W-CNT
           DISPLAY "B8192TAIL=[" W-OUT(8189:4) "]"
           MOVE FUNCTION LENGTH(FUNCTION UPPER-CASE(W-BIG)) TO W-LEN
           DISPLAY "UC=" W-LEN
           MOVE FUNCTION LENGTH(FUNCTION CONCAT(W-HLF W-HLF)) TO W-LEN
           DISPLAY "CC=" W-LEN
           MOVE FUNCTION LENGTH(
               FUNCTION SUBSTITUTE(W-HLF "b" "bb")) TO W-LEN
           DISPLAY "SB=" W-LEN
           GOBACK.
       END PROGRAM L1RVLIM.
      *>--- test
      *> id: l1_returned_value_limit_boolean_repro
      *> rules: [DOC-A.1-93]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO 15.4 Returned values, at BOOLEAN-OF-INTEGER - the one
      *> function whose returned length a program names directly
      *> (15.13.4 r1: a boolean item of argument-2 positions), so the
      *> over-maximum leg can be asked without building the value.
      *> docs/CONFORMANCE.md row DOC-A.1-93; the sibling golden
      *> l1_returned_value_length_limit witnesses the functions whose
      *> length grows from their data.
      *>
      *> THE RULE IS NOT AN ARGUMENT RULE. 15.13.3 r2 requires
      *> argument-2 to be "a positive nonzero integer", which every
      *> length below is. What the last legs violate is 15.4: "If the
      *> length of the returned value exceeds the maximum length
      *> specified by the implementor for a returned value, an
      *> EC-ARGUMENT-FUNCTION exception condition is set to exist." Row
      *> DOC-A.1-93 sets the maximum at 1,073,741,791 character
      *> positions, the carrier's ceiling (kb/Work PB2631: it is not the
      *> 8,191-position literal maximum, so 8 192 positions are a legal
      *> returned value).
      *>
      *> THE SUBSTITUTED RESULT. Checking is not enabled here, so 15.3
      *> rule 14 applies: "If the EC-ARGUMENT-FUNCTION exception
      *> condition is set to exist and checking for EC-ARGUMENT-FUNCTION
      *> is not enabled, the implementor defines the result of the
      *> function reference." Row DOC-A.1-93 defines it as A ZERO-LENGTH
      *> VALUE, read two ways:
      *>   OVER    14.9.11.4 GR1 - "If an operand is a zero-length
      *>           data item or a zero-length literal, no data is
      *>           transferred for that operand" - so the brackets close
      *>           on nothing.
      *>   OVERLEN 15.50.4 r1 - LENGTH of a boolean argument "is an
      *>           integer equal to the length of argument-1 in boolean
      *>           positions", so the length is READ OUT as the number
      *>           0. A function-identifier is a legal argument
      *>           (8.4.3.2.4 r2).
      *>
      *> AT8192 IS PAST THE LITERAL MAXIMUM AND INSIDE THIS ONE. Value 5
      *> is 101 binary and 15.13.4 r1 puts "the rightmost boolean
      *> position" at the low-order digit, so positions 8 189-8 192 are
      *> 0101.
      *>
      *> NEG IS THE DISCRIMINATOR. Argument-1 negative violates 15.13.3
      *> r1, but argument-2 is VALID, so the returned length is fully
      *> determined and row DOC-A.1-90's general clause - "the zero
      *> value of the type the function returns" - gives eight real
      *> boolean positions, not a zero-length value. Three rules, three
      *> arms, two documented answers.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1RVLBOOL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B8192 PIC 1(8192) USAGE BIT.
       01 W-LEN PIC 9(10).
       01 W-NEG PIC S9(5) VALUE -3.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "INLIMIT=[" FUNCTION BOOLEAN-OF-INTEGER(5, 8) "]"
           MOVE FUNCTION LENGTH(
               FUNCTION BOOLEAN-OF-INTEGER(5, 8)) TO W-LEN
           DISPLAY "INLIMITLEN=" W-LEN
           MOVE FUNCTION BOOLEAN-OF-INTEGER(5, 8192) TO B8192
           DISPLAY "AT8192TAIL=[" B8192(8189:4) "]"
           MOVE FUNCTION LENGTH(
               FUNCTION BOOLEAN-OF-INTEGER(5, 8192)) TO W-LEN
           DISPLAY "AT8192LEN=" W-LEN
           DISPLAY "OVER=[" FUNCTION BOOLEAN-OF-INTEGER(5, 1073741792)
               "]"
           MOVE FUNCTION LENGTH(
               FUNCTION BOOLEAN-OF-INTEGER(5, 1073741792)) TO W-LEN
           DISPLAY "OVERLEN=" W-LEN
           DISPLAY "NEG=[" FUNCTION BOOLEAN-OF-INTEGER(W-NEG, 8) "]"
           MOVE FUNCTION LENGTH(
               FUNCTION BOOLEAN-OF-INTEGER(W-NEG, 8)) TO W-LEN
           DISPLAY "NEGLEN=" W-LEN
           GOBACK.
       END PROGRAM L1RVLBOOL.
      *>--- test
      *> id: l1c12_hex_alphanumeric_every_group
      *> rules: [DOC-A.1-95, DOC-A.1-96, GR-8.3.3.2.4-5]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:8.3.3.2.4 GR5 — hex alphanumeric literal: the DOCUMENTED
      *>   no-corresponding-character result
      *> "The implementor defines the result of specifying a
      *>   hex-character-sequence-1 for which no
      *> corresponding character in that coded character set exists."
      *>   cite.py --check 8.3.3.2.4 "The implementor defines the result
      *>     of specifying a
      *>     hex-character-sequence-1 for which no corresponding
      *>       character in that coded character set
      *>     exists."  -> OK  §2023:8.3.3.2.4 GR5  (General rules)
      *> GR4: the value is "a string of alphanumeric characters, each of
      *>   which has the bit configuration
      *> specified by one occurrence of hex-character-sequence-1"
      *>   cite.py -> OK  §2023:8.3.3.2.4 GR4  (General rules)
      *> SR6 (two digits per character is the implementor's choice,
      *>   docs/CONFORMANCE.md DOC-A.1-95):
      *>   cite.py --check 8.3.3.2.3 "Each hex-character-sequence-1
      *>     shall consist of the number of
      *>     hexadecimal digits that the implementor has specified as
      *>       the number of hexadecimal digits that
      *>     map to an alphanumeric character."  -> OK  §2023:8.3.3.2.3 SR6
      *>       (Syntax rules)
      *> ORD (§2023:15.70.4 RV1: "the ordinal position of argument-1 in the
      *>   current alphanumeric program
      *> collating sequence"  -> cite.py OK  §2023:15.70.4 RV1
      *> THE DOCUMENTED CHOICE (docs/CONFORMANCE.md row DOC-A.1-95):
      *>   "The case does not arise: every
      *> hex-character-sequence has a corresponding character." Group hh
      *>   is the character with that DISPLAY byte (U+00hh, except
      *>   FF, which is U+FFFF by the storage-byte law), stored
      *> "including the control codes 00-1F, 7F and 80-9F, with no
      *>   diagnostic and no exception
      *> condition. Example: X"80FF0041" is four characters whose
      *>   FUNCTION ORD values are 129, 65536, 1
      *> and 66."  (Native collating sequence: ordinal = code + 1.)
      *> DERIVATION OF THE EXPECTED OUTPUT:
      *>   X"80FF0041" is four characters, one per group
      *>     => LEN:4
      *>   its characters' ORD values: 80->129, FF->65536, 00->1, 41->66
      *>     => ORD:00129 65536 00001 00066
      *>   the edge groups 1F, 7F, 9F in WS-H: 31+1, 127+1, 159+1
      *>     => ORD:00032 00128 00160
      *>   X"41" is the character "A" (same bit configuration, GR4)
      *>     => EQ-A
      *>   with every EC checked, no exception condition is raised by
      *>     any
      *>   of these literals (none is "missing" a character)
      *>     => NO-EC
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C12L.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-G    PIC X(4).
       01  WS-H    PIC X(3) VALUE X"1F7F9F".
       01  O1      PIC 9(5).
       01  O2      PIC 9(5).
       01  O3      PIC 9(5).
       01  O4      PIC 9(5).
       01  WS-LEN  PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE X"80FF0041" TO WS-G.
           MOVE FUNCTION LENGTH(X"80FF0041") TO WS-LEN.
           DISPLAY "LEN:" WS-LEN.
           MOVE FUNCTION ORD(WS-G(1:1)) TO O1.
           MOVE FUNCTION ORD(WS-G(2:1)) TO O2.
           MOVE FUNCTION ORD(WS-G(3:1)) TO O3.
           MOVE FUNCTION ORD(WS-G(4:1)) TO O4.
           DISPLAY "ORD:" O1 " " O2 " " O3 " " O4.
           MOVE FUNCTION ORD(WS-H(1:1)) TO O1.
           MOVE FUNCTION ORD(WS-H(2:1)) TO O2.
           MOVE FUNCTION ORD(WS-H(3:1)) TO O3.
           DISPLAY "ORD:" O1 " " O2 " " O3.
           IF X"41" = "A"
               DISPLAY "EQ-A"
           ELSE
               DISPLAY "NE-A"
           END-IF.
           IF FUNCTION EXCEPTION-STATUS = SPACES
               DISPLAY "NO-EC"
           ELSE
               DISPLAY "EC:" FUNCTION EXCEPTION-STATUS
           END-IF.
           GOBACK.
       END PROGRAM L1C12L.
      *>--- test
      *> id: l1_dns_a1_99_ec_imp_level2_valid
      *> rules: [DOC-A.1-99, DOC-A.1-100]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:14.6.13.1.1 — the level-2 name EC-IMP stays valid when
      *> no EC-IMP-suffix is provided (Annex A.1 item 99, Not provided):
      *> the complement of the negative/l1-dns-a1-99-* refusals.
      *>
      *> THE RULES. §2023:14.6.13.1.1: "Level-2 consists of the exception-
      *>   names EC-ARGUMENT, EC-BOUND, EC-DATA, EC-EXTERNAL, EC-FLOW,
      *>   EC-FUNCTION, EC-I-O, EC-IMP" ...   OK  §2023:14.6.13.1.1
      *> §2023:7.3.25.3 SR2: "Exception-name-1 shall be one of the exception
      *>   names listed in 14.6.13.1, Exception conditions."
      *>   OK  §2023:7.3.25.3 SR2
      *> §2023:7.3.25.4 GR3: "if exception-name-1 is one of the level-2
      *>   exception-names, the effect is as if that TURN directive were
      *>   specified containing all exception-names that are subordinate
      *>   to that level-2 exception-name"   OK  §2023:7.3.25.4 GR3
      *>
      *> THE DOCUMENTED CHOICE, docs/CONFORMANCE.md DOC-A.1-99: "The
      *>   level-2 name EC-IMP is still valid wherever Table 13 allows a
      *>   level-2 name, and no level-3 condition exists under it."
      *>
      *> WHY IT IS OWED. The refusal of EC-IMP-suffix (kb/Work PB1531)
      *>   must not over-reach to the level-2 name itself, which is
      *>   LISTED in §2023:14.6.13.1.1 whatever the implementor provides.
      *>
      *> DERIVATION. The >>TURN names a listed level-2 name, legal by
      *>   SR2; by GR3 it enables checking for the level-3 names under
      *>   EC-IMP, of which none exist, so it enables nothing. The USE
      *>   declarative names the same listed name (USE Format 3
      *>   exception-name-1). No statement raises any condition, so the
      *>   declarative never runs and the one DISPLAY prints
      *>   EC-IMP-L2=OK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1DNS99P.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-IMP.
       D-PARA.
           DISPLAY "HANDLER".
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
       >>TURN EC-IMP CHECKING ON
           DISPLAY "EC-IMP-L2=OK".
           GOBACK.
       END PROGRAM L1DNS99P.
