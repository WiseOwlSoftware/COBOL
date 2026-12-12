*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1179_string_into_national_receiver
*> rules: [GR-14.9.43.4-1, GR-14.9.43.4-2, GR-14.9.43.4-3, GR-14.9.43.4-6, GR-14.9.43.4-7]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> PB1179 - ISO 14.9.43.3 SR1 admits an identifier-3 of usage
      *>   national; 14.9.43.4 GR3 a) moves the characters national-to-
      *>   national when identifier-3 is class national, and GR7 changes
      *>   only the positions written; GR2 makes a figurative constant an
      *>   implicit ONE-character item of identifier-3's usage.
      *> cite.py --check 14.9.43.3 "all identifiers, except identifier-4,
      *>   shall be described implicitly or explicitly as usage display or
      *>   national" -> OK  14.9.43.3 1)
      *> cite.py --find "national-to-national moves" -> OK  14.9.43.4 3) a)
      *> Derivation (national receivers; unwritten positions keep content):
      *>   A NS "AB-C" into NOUT "........": "AB-C....".
      *>   B "AB" (delimited by N"-") then N"-Z" into NB "XXXXXX": "AB-ZXX".
      *>   C pointer 3 into "........": positions 3-6 written, pointer 7:
      *>     "..AB-C..".
      *>   G a GROUP-USAGE NATIONAL receiver "......": "XY" written at the
      *>     start: NG1 "XY." NG2 "...".
      *>   F SPACE (one national space) into "....": " ...".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1179.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NS PIC N(4) VALUE N"AB-C".
       01 NOUT PIC N(8) VALUE N"........".
       01 NB PIC N(6) VALUE N"XXXXXX".
       01 NP PIC 99 VALUE 3.
       01 NG GROUP-USAGE NATIONAL.
          05 NG1 PIC N(3) VALUE N"...".
          05 NG2 PIC N(3) VALUE N"...".
       01 NX PIC N(2) VALUE N"XY".
       01 NF PIC N(4) VALUE N"....".
       PROCEDURE DIVISION.
           STRING NS DELIMITED BY SIZE INTO NOUT
           DISPLAY "A[" NOUT "]"
           STRING NS DELIMITED BY N"-" N"-Z" DELIMITED BY SIZE INTO NB
           DISPLAY "B[" NB "]"
           MOVE N"........" TO NOUT
           STRING NS DELIMITED BY SIZE INTO NOUT WITH POINTER NP
           DISPLAY "C[" NOUT "] " NP
           STRING NX DELIMITED BY SIZE INTO NG
           DISPLAY "G[" NG1 "][" NG2 "]"
           STRING SPACE DELIMITED BY SIZE INTO NF
           DISPLAY "F[" NF "]"
           GOBACK.
END PROGRAM PB1179.
*>--- test
*> id: pb1179_string_receiver_arms
*> rules: [GR-14.9.43.4-1, GR-14.9.43.4-6, GR-14.9.43.4-7, GR-14.9.43.4-8, GR-14.9.43.4-9]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB1179 - the national, dynamic-length and USAGE DISPLAY boolean
      *>   arms of the STRING statement's identifier-3 (ISO 14.9.43).
      *> cite.py --check 14.9.43.4 "Before each move of a character to the
      *>   data item referenced by identifier-3" -> OK  14.9.43.4 8)
      *> cite.py --check 14.9.43.4 "the current length of the data item is
      *>   used to determine the number of characters moved" -> OK 1)
      *> cite.py --check 14.9.43.4 "only the portion of the data item
      *>   referenced by identifier-3 that was referenced during the
      *>   execution of the STRING statement is changed" -> OK  7)
      *> cite.py --check 14.9.43.4 "If, at the time of execution of a STRING
      *>   statement with the NOT ON OVERFLOW phrase" -> OK  9)
      *> Derivation (national receiver NOUT PIC N(3) "...", sender
      *>   NS PIC N(4) "AB-C"; positions count national characters):
      *>   A pointer 1: "AB-" move at 1-3 (pointer 4); before C the pointer
      *>     4 exceeds 3 (GR8): ON OVERFLOW runs, NOUT "AB-", pointer 04.
      *>   B pointer 0 is below one before the first move (GR8): nothing is
      *>     transferred, NOUT keeps "...", the pointer stays 00 (GR6).
      *>   C pointer 2, "XY" fills 2-3, pointer 4, no GR8 condition (GR9):
      *>     NOT ON OVERFLOW runs, NOUT ".XY" (GR7), pointer 04.
      *>   D pointer 4 exceeds 3 before the first move: ON OVERFLOW, NOUT
      *>     unchanged, pointer 04.
      *>   E "AB-C" delimited by N"B" sends "A" into "12345": "A2345".
      *>   F dynamic-length sender "XYZ" delimited by SIZE moves its
      *>     CURRENT length 3, not the limit 8 (GR1): "XYZQ" then pointer 5.
      *>   G the same for a dynamic-length national sender: "UVWQ", 05.
      *>   H dynamic-length national receiver "AB": "CD" fills 1-2 -> "CD";
      *>     pointer 3 "EF" fills 3-4 over the widened image -> "CDEF".
      *>   I a USAGE DISPLAY boolean receiver (SR1 admits usage display) is
      *>     a string of '0'/'1' characters: B"101" -> "10100000" (GR7).
      *>   J a USAGE NATIONAL boolean receiver (SR1 admits usage national)
      *>     likewise: B"10" then B"1" -> "101" over "000000" -> "101000".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1179B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NS PIC N(4) VALUE N"AB-C".
       01 NOUT PIC N(3) VALUE N"...".
       01 NP PIC 99 VALUE 1.
       01 NQ PIC N(5) VALUE N"12345".
       01 D1 PIC X DYNAMIC LENGTH LIMIT 8.
       01 N1 PIC N DYNAMIC LENGTH LIMIT 8.
       01 NR PIC N DYNAMIC LENGTH LIMIT 6.
       01 AR PIC X(12) VALUE ALL ".".
       01 NA PIC N(12) VALUE ALL N".".
       01 BR PIC 1(8) VALUE B"00000000".
       01 BN PIC 1(6) USAGE NATIONAL VALUE B"000000".
       PROCEDURE DIVISION.
           STRING NS DELIMITED BY SIZE INTO NOUT WITH POINTER NP
               ON OVERFLOW DISPLAY "A-OV[" NOUT "] " NP
               NOT ON OVERFLOW DISPLAY "A-NOV"
           END-STRING
           MOVE N"..." TO NOUT
           MOVE 0 TO NP
           STRING NS DELIMITED BY SIZE INTO NOUT WITH POINTER NP
               ON OVERFLOW DISPLAY "B-OV[" NOUT "] " NP
               NOT ON OVERFLOW DISPLAY "B-NOV"
           END-STRING
           MOVE 2 TO NP
           STRING N"XY" DELIMITED BY SIZE INTO NOUT WITH POINTER NP
               ON OVERFLOW DISPLAY "C-OV[" NOUT "] " NP
               NOT ON OVERFLOW DISPLAY "C-NOV[" NOUT "] " NP
           END-STRING
           MOVE 4 TO NP
           STRING N"X" DELIMITED BY SIZE INTO NOUT WITH POINTER NP
               ON OVERFLOW DISPLAY "D-OV[" NOUT "] " NP
               NOT ON OVERFLOW DISPLAY "D-NOV"
           END-STRING
           STRING NS DELIMITED BY N"B" INTO NQ
               NOT ON OVERFLOW DISPLAY "E[" NQ "]"
           END-STRING
           MOVE "XYZ" TO D1
           MOVE 1 TO NP
           STRING D1 DELIMITED BY SIZE "Q" DELIMITED BY SIZE
               INTO AR WITH POINTER NP
           DISPLAY "F[" AR "] " NP
           MOVE N"UVW" TO N1
           MOVE 1 TO NP
           STRING N1 DELIMITED BY SIZE N"Q" DELIMITED BY SIZE
               INTO NA WITH POINTER NP
           DISPLAY "G[" NA "] " NP
           MOVE N"AB" TO NR
           STRING N"CD" DELIMITED BY SIZE INTO NR
           DISPLAY "H1[" NR "]"
           MOVE 3 TO NP
           STRING N"EF" DELIMITED BY SIZE INTO NR WITH POINTER NP
           DISPLAY "H2[" NR "]"
           STRING B"101" DELIMITED BY SIZE INTO BR
           DISPLAY "I[" BR "]"
           STRING B"10" B"1" DELIMITED BY SIZE INTO BN
           DISPLAY "J[" BN "]"
           GOBACK.
END PROGRAM PB1179B.
*>--- test
*> id: pb871_dynamic_length_receivers
*> rules: [GR-14.9.43.4-7, GR-14.9.48.4-11]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB871 - a DYNAMIC-LENGTH elementary item as the RECEIVING operand of every verb
      *> that transfers "according to the rules for the MOVE statement", not only MOVE.
      *> 8.5.1.10.4: "If a dynamic-length elementary item is a receiving operand and is not
      *> reference-modified, the new value becomes the content of the item. The new length of the
      *> dynamic-length elementary item is determined by the length of new content." ... "If the
      *> maximum length is reached, the value is truncated on the right as necessary." 14.9.25.4 GR8
      *> routes a MOVE there; UNSTRING (14.9.48.4 GR11c/d) and ACCEPT (14.9.1.4 GR6) move "according
      *> to the rules for the MOVE statement". Every expected value below is derived from those rules:
      *>
      *> UNS  UNSTRING "AB,CDEFGHIJ" DELIMITED BY "," INTO D1 DELIMITER IN D2 -> D1 "AB" LEN 2,
      *>      D2 "," LEN 1 (the delimiter moved as an elementary alphanumeric item, GR11d).
      *> UNS2 without DELIMITED BY, GR11b examines "the size of the current receiving area": D3's
      *>      MAXIMUM size, 8 (DETERMINATION D-DL2, docs/CONFORMANCE.md 3) -> "ABCDEFGH" LEN 8.
      *> ACC  ACCEPT D4 FROM DAY-OF-WEEK: GR12's one-digit conceptual item -> LEN 1; FROM DATE:
      *>      GR7's six digits (YYMMDD) -> LEN 6 (the digits themselves are the clock's, not asserted).
      *> STRING - 14.9.43.4 GR7 changes "only the portion of the data item referenced by identifier-3
      *>      that was referenced", so STRING is NOT a replacement: D-DL2 makes the receiver's size
      *>      its maximum, and the new length (8.5.1.10.4) is the old content's, extended through the
      *>      last position written:
      *> STR1 "XY" into the 8-character "ABCDEFGH" -> "XYCDEFGH" LEN 8 (positions 3-8 untouched).
      *> STR2 "XYZ" into an EMPTY item -> "XYZ" LEN 3 (it overflowed at the first character before).
      *> STR3 "Q" WITH POINTER 5 into the 3-character "XYZ" -> position 4 is a grown position, a
      *>      space (the character 14.9.39.4 GR39 gives any position a dynamic item grows by) ->
      *>      "XYZ Q" LEN 5, POINTER 6.
      *> STR4 12 characters into the 5-character item: positions 1-8 (the maximum) are written and
      *>      the ninth character overflows (GR8) -> "ABCDEFGH" LEN 8, OVERFLOW.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB871DYNLENRECEIVERS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-S PIC X(11) VALUE "AB,CDEFGHIJ".
       01 D1 PIC X DYNAMIC LENGTH LIMIT IS 8.
       01 D2 PIC X DYNAMIC LENGTH LIMIT IS 8.
       01 D3 PIC X DYNAMIC LENGTH LIMIT IS 8.
       01 D4 PIC X DYNAMIC LENGTH LIMIT IS 8.
       01 D5 PIC X DYNAMIC LENGTH LIMIT IS 8.
       01 D6 PIC X DYNAMIC LENGTH LIMIT IS 8.
       01 L  PIC 99.
       01 L2 PIC 99.
       01 P  PIC 99.
       PROCEDURE DIVISION.
           UNSTRING WS-S DELIMITED BY "," INTO D1 DELIMITER IN D2
           MOVE FUNCTION LENGTH(D1) TO L
           MOVE FUNCTION LENGTH(D2) TO L2
           DISPLAY "UNS  [" D1 "] " L " [" D2 "] " L2
           MOVE "ABCDEFGHIJ" TO WS-S
           UNSTRING WS-S INTO D3
           MOVE FUNCTION LENGTH(D3) TO L
           DISPLAY "UNS2 [" D3 "] " L
           ACCEPT D4 FROM DAY-OF-WEEK
           MOVE FUNCTION LENGTH(D4) TO L
           DISPLAY "ACC  " L
           ACCEPT D4 FROM DATE
           MOVE FUNCTION LENGTH(D4) TO L
           DISPLAY "ACC  " L
           MOVE "ABCDEFGH" TO D5
           STRING "XY" DELIMITED BY SIZE INTO D5
           MOVE FUNCTION LENGTH(D5) TO L
           DISPLAY "STR1 [" D5 "] " L
           STRING "XYZ" DELIMITED BY SIZE INTO D6
             ON OVERFLOW DISPLAY "STR2 OVERFLOW"
           END-STRING
           MOVE FUNCTION LENGTH(D6) TO L
           DISPLAY "STR2 [" D6 "] " L
           MOVE 5 TO P
           STRING "Q" DELIMITED BY SIZE INTO D6 WITH POINTER P
           MOVE FUNCTION LENGTH(D6) TO L
           DISPLAY "STR3 [" D6 "] " L " " P
           MOVE "12345" TO D6
           STRING "ABCDEFGHIJKL" DELIMITED BY SIZE INTO D6
             ON OVERFLOW DISPLAY "STR4 OVERFLOW"
           END-STRING
           MOVE FUNCTION LENGTH(D6) TO L
           DISPLAY "STR4 [" D6 "] " L
           GOBACK.
END PROGRAM PB871DYNLENRECEIVERS.
*>--- test
*> id: da7-string-into-binary
*> rules: [SR-14.9.43.3-1]
*> portable: unverified
*>---
*> ISO 14.9.43.3 SR1 - every STRING identifier except the POINTER shall be usage display or
*> national. A GROUP receiver stays LEGAL (14.9.43.4 GR3a routes the transfer through the
*> alphanumeric MOVE rules, which admit a group); only an ELEMENTARY non-display receiver is
*> barred. DA7: previously a RUN-TIME throw. Edition-invariant.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGDA7STRINGINTOBIN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 C PIC S9(4) COMP VALUE 0.
01 X PIC X(5) VALUE "abcde".
PROCEDURE DIVISION.
MAIN.
    STRING X DELIMITED BY SIZE INTO C.
    STOP RUN.
*>--- test
*> id: pb177-string-into-windowed-comp
*> rules: [SR-14.9.43.3-1]
*> portable: unverified
*>---
      *> ISO 14.9.43.3 SR1: "all identifiers, except identifier-4, shall be described implicitly or explicitly
      *> as usage display or national" - identifier-4 is the POINTER, so the INTO receiver is covered.
      *> kb/Work PB177 leg D claimed a WINDOWED receiver skipped this screen and was accepted silently. MEASURED
      *> ACROSS SEVEN RECEIVER SHAPES AND DISSOLVED: the bind screen tests the ITEM'S DESCRIPTION (its usage),
      *> which is exactly what leg D asked the fix to be, so native COMP/COMP-5/PACKED/COMP-1 and their Tier-B
      *> REDEFINES windows are all rejected, while a windowed usage-DISPLAY item is correctly ACCEPTED. This
      *> fixture LOCKS the measured fact: the bind screen still carries a StoreAsImage conjunct, so a future
      *> change that promotes a non-display leaf must fail here rather than silently re-open the hole.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB177N6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "0000".
       01 W REDEFINES A PIC S9(4) COMP.
       PROCEDURE DIVISION.
       MAIN.
           STRING "AB" DELIMITED SIZE INTO W.
           STOP RUN.
*>--- test
*> id: pb3228-string-bit-group-delimiter
*> rules: [SR-14.9.43.3-1]
*> portable: unverified
*>---
*> kb/Work PB3228 - ISO 14.9.43.3 SR1 reaches identifier-2 (the DELIMITED BY item) as well: "all identifiers, except
*> identifier-4, shall be described implicitly or explicitly as usage display or national." A GROUP-USAGE BIT group is
*> treated as an elementary item of usage bit (13.18.29.4 GR1 b), so it is not a delimiter STRING admits.
*> GROUP-USAGE BIT is COBOL-2002, so 85 refuses the clause itself instead.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3228S2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BG GROUP-USAGE BIT.
          05 B1 PIC 1(8) VALUE B"01000001".
       01 S PIC X(8) VALUE "ABCDEFGH".
       01 R PIC X(40).
       PROCEDURE DIVISION.
       MAIN.
           STRING S DELIMITED BY BG INTO R
           STOP RUN.
*>--- test
*> id: pb3228-string-bit-group-receiver
*> rules: [SR-14.9.43.3-1]
*> portable: unverified
*>---
*> kb/Work PB3228 - ISO 14.9.43.3 SR1 reaches identifier-3 (the INTO receiver): "all identifiers, except
*> identifier-4, shall be described implicitly or explicitly as usage display or national." A GROUP-USAGE BIT group
*> is treated as an elementary item of usage bit (13.18.29.4 GR1 b), so STRING ... INTO a bit group is a syntax
*> error. The same function screens the sending and the receiving positions (kb/Work PB664).
*> GROUP-USAGE BIT is COBOL-2002, so 85 refuses the clause itself instead.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3228S3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BG GROUP-USAGE BIT.
          05 B1 PIC 1(8) VALUE B"00000000".
       01 S PIC X(1) VALUE "A".
       PROCEDURE DIVISION.
       MAIN.
           STRING S DELIMITED BY SIZE INTO BG
           STOP RUN.
*>--- test
*> id: pb3228-string-bit-group-sender
*> rules: [SR-14.9.43.3-1]
*> portable: unverified
*>---
*> kb/Work PB3228 - ISO 14.9.43.3 SR1: "all identifiers, except identifier-4, shall be described implicitly or
*> explicitly as usage display or national." A GROUP-USAGE BIT group "is treated as though it were an elementary
*> data item of usage bit and class and category boolean" (13.18.29.4 GR1 b), so identifier-1 here is described as
*> usage bit and the statement is a syntax error. STRING's private re-derivation of the usage sentence read only
*> elementary PICTUREs and strongly-typed groups, so the bit group fell through and the bit string was sent as
*> characters; INSPECT, asking the one usage predicate, refused the same group (pb856-inspect-identifier1-bit-group).
*> GROUP-USAGE BIT is COBOL-2002, so 85 refuses the clause itself instead.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3228S1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BG GROUP-USAGE BIT.
          05 B1 PIC 1(8) VALUE B"01000001".
          05 B2 PIC 1(8) VALUE B"01000010".
       01 R PIC X(40).
       PROCEDURE DIVISION.
       MAIN.
           STRING BG DELIMITED BY SIZE INTO R
           STOP RUN.
*>--- test
*> id: pb3665-string-boolean-function-sender
*> rules: [SR-14.9.43.3-1]
*> portable: unverified
*>---
*> kb/Work PB3665 - 15.2 2): "Boolean functions have an implicit usage bit", which is neither display nor
*> national, so FUNCTION BOOLEAN-OF-INTEGER is no STRING sender under ISO 14.9.43.3 SR1 (it compiled and sent
*> the bit string "0111"). Boolean functions are COBOL-2002, so 85 refuses the function itself instead.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3665SB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 7.
       01 R PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           STRING FUNCTION BOOLEAN-OF-INTEGER(N 4)
               DELIMITED BY SIZE INTO R
           STOP RUN.
*>--- test
*> id: pb3665-string-integer-function-delimiter
*> rules: [SR-14.9.43.3-1]
*> portable: unverified
*>---
*> kb/Work PB3665 - the DELIMITED BY position of pb3665-string-integer-function-sender: identifier-2 is an
*> identifier too, so ISO 14.9.43.3 SR1 ("all identifiers, except identifier-4, shall be described implicitly or
*> explicitly as usage display or national") refuses an integer function there for the same reason (15.2 5)
*> states no usage). Unchanged at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3665SD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 7.
       01 R PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           STRING "ab" DELIMITED BY FUNCTION INTEGER(N) INTO R
           STOP RUN.
*>--- test
*> id: pb3665-string-integer-function-sender
*> rules: [SR-14.9.43.3-1]
*> portable: unverified
*>---
*> kb/Work PB3665 - ISO 14.9.43.3 SR1: "all identifiers, except identifier-4, shall be described implicitly or
*> explicitly as usage display or national." A function-identifier is the data item its 15.2 type describes
*> (8.4.3.2.1), and 15.2 gives an alphanumeric function an implicit usage display and a national function an
*> implicit usage national, but states NO usage for an integer function (15.2 5): "an operational sign and no
*> digits to the right of the decimal point"), so FUNCTION INTEGER(N) is not described as usage display or
*> national and is no STRING sending operand. The statement compiled clean and sent the value's digits.
*> The control is pb3665_string_function_usage_controls (an alphanumeric function is admitted). Unchanged at
*> every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3665SI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 7.
       01 R PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           STRING FUNCTION INTEGER(N) DELIMITED BY SIZE INTO R
           STOP RUN.
*>--- test
*> id: pb3665-string-length-function-delimiter
*> rules: [SR-14.9.43.3-1]
*> portable: unverified
*>---
*> kb/Work PB3665 - the DELIMITED BY position of pb3665-string-length-function-sender. The folded FUNCTION
*> LENGTH is identifier-2, a function-identifier (8.4.3.2.1), and 15.2 gives no integer function a usage, so
*> ISO 14.9.43.3 SR1 refuses it; the old diagnostic called it "a numeric literal". Unchanged at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3665LD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 G-A PIC X(3).
          05 G-B PIC X(4).
       01 R PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           STRING "ab" DELIMITED BY FUNCTION LENGTH(G) INTO R
           STOP RUN.
