      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1908_string_overlap_delimiter
      *> rules: [GR-14.9.43.4-10]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> PB1908 -- STRING overlap: a DELIMITED BY operand
      *> (identifier-2) shares storage with the receiving item
      *> (identifier-3).
      *> ISO 14.9.43.4 GR10 / Annex A.2 item 60: the result is
      *> undefined; 4.4 2): a run unit that allows it is conforming.
      *> Documented implementor choice (docs/CONFORMANCE.md D-STR2,
      *> GnuCOBOL 3.2 libcob strings.c cob_string_delimited keeps
      *> the delimiter's storage and cob_string_append examines it
      *> when the transfer begins): an identifier delimiter an
      *> earlier transfer stored into delimits by what it holds
      *> then. Each leg also names the SNAPSHOT result.
      *> D1: "x" fills WS-R1(1:1), the delimiter WS-R1(1:1) is then
      *>     "x"; "12x34" is cut at its "x": "12" fills 2-3.
      *>     Result x12defghijkl. Snapshot: x12x34ghijkl.
      *> D2: WS-DD is the first byte of the receiving group WS-DG;
      *>     ";" fills it, so "ab;cd" is cut at ";" and "ab" fills
      *>     2-3. Result ;ab....... Snapshot: ;ab;cd....
      *> D3: the delimiter is the two bytes WS-R3(1:2); "ab" fills
      *>     them, so "1ab2" is cut at "ab": "1" fills 3.
      *>     Result ab1....... Snapshot: ab1ab2...
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1908S2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R1  PIC X(12) VALUE ",bcdefghijkl".
       01 WS-DG.
          05 WS-DD PIC X VALUE ",".
          05 WS-DR PIC X(9) VALUE ".........".
       01 WS-R3  PIC X(10) VALUE "--........".
       PROCEDURE DIVISION.
           STRING "x" DELIMITED BY SIZE
                  "12x34" DELIMITED BY WS-R1(1:1)
               INTO WS-R1
           END-STRING
           DISPLAY "D1 [" WS-R1 "]"
           STRING ";" DELIMITED BY SIZE
                  "ab;cd" DELIMITED BY WS-DD
               INTO WS-DG
           END-STRING
           DISPLAY "D2 [" WS-DG "]"
           STRING "ab" DELIMITED BY SIZE
                  "1ab2" DELIMITED BY WS-R3(1:2)
               INTO WS-R3
           END-STRING
           DISPLAY "D3 [" WS-R3 "]"
           GOBACK.
       END PROGRAM PB1908S2.
      *>--- test
      *> id: pb1908_string_overlap_function
      *> rules: [GR-14.9.43.4-10]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> PB1908/PB4973 -- STRING with a FUNCTION operand whose
      *> argument shares storage with the receiving item
      *> (identifier-3).
      *> ISO 8.4.3.2.4 GR1: a function-identifier references a
      *> temporary data item whose value is determined when the
      *> function is referenced; 14.6.4 7): the identifiers of a
      *> statement are evaluated in left to right order as the
      *> first operation. No transfer stores into the temporary
      *> item, so 14.9.43.4 GR10 (overlap undefined) never reaches
      *> a function: it is evaluated ONCE, before any character
      *> moves (docs/CONFORMANCE.md D-STR4). GnuCOBOL 3.2 evaluates
      *> it again when its transfer begins; the standard controls.
      *> F1: FUNCTION UPPER-CASE(WS-F) is ABCDEFGH of the original
      *>     WS-F, of which six characters fit after "xy" (GR8).
      *>     Result xyABCDEF.
      *> F2: the delimiter FUNCTION UPPER-CASE(WS-X(1:1)) is "Q"
      *>     of the original WS-X, so "12Z34Q56" is cut at "Q":
      *>     "12Z34" fills 2-6. Result z12Z34....
      *> F3: the function's argument is WS-S, outside the receiver.
      *>     Result ab-ABC-...
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1908S5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-F   PIC X(8) VALUE "abcdefgh".
       01 WS-X   PIC X(10) VALUE "Q.........".
       01 WS-S   PIC X(3) VALUE "abc".
       01 WS-Y   PIC X(10) VALUE "..........".
       PROCEDURE DIVISION.
           STRING "xy" DELIMITED BY SIZE
                  FUNCTION UPPER-CASE(WS-F) DELIMITED BY SIZE
               INTO WS-F
           END-STRING
           DISPLAY "F1 [" WS-F "]"
           STRING "z" DELIMITED BY SIZE
                  "12Z34Q56" DELIMITED BY FUNCTION UPPER-CASE(WS-X(1:1))
               INTO WS-X
           END-STRING
           DISPLAY "F2 [" WS-X "]"
           STRING "ab-" DELIMITED BY SIZE
                  FUNCTION UPPER-CASE(WS-S) DELIMITED BY SIZE
                  "-" DELIMITED BY SIZE
               INTO WS-Y
           END-STRING
           DISPLAY "F3 [" WS-Y "]"
           GOBACK.
       END PROGRAM PB1908S5.
      *>--- test
      *> id: pb1908_string_overlap_linkage
      *> rules: [GR-14.9.43.4-10]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> PB1908 -- STRING overlap through CALL BY REFERENCE: the
      *> sending, delimiter and receiving LINKAGE items are one
      *> storage area.
      *> ISO 14.9.43.4 GR10 / Annex A.2 item 60: the result is
      *> undefined; 4.4 2): a run unit that allows it is conforming.
      *> Documented implementor choice (docs/CONFORMANCE.md D-STR1
      *> and D-STR2; GnuCOBOL 3.2 libcob strings.c moves in place):
      *> the compiler cannot tell where a LINKAGE item lives, so
      *> every STRING that names one reads it at its own transfer.
      *> K1: LK-A and LK-D are the whole of WS-REC, as is LK-R.
      *>     "XY" fills 1-2 (WS-REC = XYCDEFGHIJKL); the sender LK-A
      *>     is then XYCDEFGHIJKL and its first ten characters fill
      *>     3-12 (the library moves the sender as it stood when
      *>     the transfer began); the sender is longer than the
      *>     room left, so ON OVERFLOW runs. Result XYXYCDEFGHIJ.
      *>     (A snapshot gives XYABCDEFGHIJ.)
      *> K2: the delimiter LK-D(1:1) and LK-R2 are the whole of
      *>     WS-RC2 (Xbcdef). "q" fills 1, so "12q34" is cut at
      *>     "q": "12" fills 2-3. Result q12def.
      *>     (A snapshot delimiter "X" gives q12q34.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1908S4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REC PIC X(12) VALUE "ABCDEFGHIJKL".
       01 WS-RC2 PIC X(6) VALUE "Xbcdef".
       PROCEDURE DIVISION.
           CALL "PB1908S4S" USING WS-REC WS-REC WS-RC2 WS-RC2
           DISPLAY "K1 REC=[" WS-REC "]"
           DISPLAY "K2 REC=[" WS-RC2 "]"
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1908S4S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-A   PIC X(12).
       01 LK-R   PIC X(12).
       01 LK-D   PIC X(6).
       01 LK-R2  PIC X(6).
       PROCEDURE DIVISION USING LK-A LK-R LK-D LK-R2.
           STRING "XY" DELIMITED BY SIZE
                  LK-A DELIMITED BY SIZE
               INTO LK-R
               ON OVERFLOW DISPLAY "K1 OVERFLOW"
           END-STRING
           STRING "q" DELIMITED BY SIZE
                  "12q34" DELIMITED BY LK-D(1:1)
               INTO LK-R2
           END-STRING
           GOBACK.
       END PROGRAM PB1908S4S.
       END PROGRAM PB1908S4.
      *>--- test
      *> id: pb1908_string_overlap_pointer
      *> rules: [GR-14.9.43.4-10]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> PB1908 -- STRING overlap: the POINTER item (identifier-4)
      *> shares storage with the receiving item (identifier-3), or
      *> with a sending item.
      *> ISO 14.9.43.4 GR10 / Annex A.2 item 60: the result is
      *> undefined; 4.4 2): a run unit that allows it is conforming.
      *> Documented implementor choice (docs/CONFORMANCE.md D-STR3,
      *> GnuCOBOL 3.2 libcob strings.c: cob_string_init reads the
      *> pointer ONCE, cob_string_finish stores it LAST): the
      *> pointer's initial value governs the whole statement,
      *> stores into the pointer item during it do not move the
      *> transfer, and the final pointer value overwrites them.
      *> P1: WS-P1 (1) is the first two bytes of WS-G1; "WXYZ" is
      *>     moved from position 1, over the pointer; the pointer
      *>     is then stored: 05. Result 05YZcdefghij, pointer 05.
      *> P2: WS-P2 (3) is bytes 3-4 of WS-G2; "ab" fills 3-4 (the
      *>     pointer item), "cd" fills 5-6 although the item now
      *>     holds "ab"; the pointer is then stored: 07.
      *>     Result ..07cd.., pointer 07.
      *> P3: the pointer is also a sender: WS-P3 (1) is bytes 1-2
      *>     of WS-G3; "AB" fills 1-2, so the sender WS-P3 is then
      *>     "AB" and fills 3-4; the pointer is then stored: 05.
      *>     Result 05ABefgh. (A snapshot sender gives 0501efgh.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1908S3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-G1.
          05 WS-P1 PIC 99 VALUE 1.
          05 WS-F1 PIC X(10) VALUE "abcdefghij".
       01 WS-G2.
          05 WS-F2 PIC XX VALUE "..".
          05 WS-P2 PIC 99 VALUE 3.
          05 WS-F3 PIC XX VALUE "..".
          05 WS-F4 PIC XX VALUE "..".
       01 WS-G3.
          05 WS-P3 PIC 99 VALUE 1.
          05 WS-F5 PIC X(6) VALUE "cdefgh".
       PROCEDURE DIVISION.
           STRING "WXYZ" DELIMITED BY SIZE
               INTO WS-G1 WITH POINTER WS-P1
           END-STRING
           DISPLAY "P1 [" WS-G1 "] P=" WS-P1
           STRING "ab" DELIMITED BY SIZE
                  "cd" DELIMITED BY SIZE
               INTO WS-G2 WITH POINTER WS-P2
           END-STRING
           DISPLAY "P2 [" WS-G2 "] P=" WS-P2
           STRING "AB" DELIMITED BY SIZE
                  WS-P3 DELIMITED BY SIZE
               INTO WS-G3 WITH POINTER WS-P3
           END-STRING
           DISPLAY "P3 [" WS-G3 "] P=" WS-P3
           GOBACK.
       END PROGRAM PB1908S3.
      *>--- test
      *> id: pb1908_string_overlap_sender
      *> rules: [GR-14.9.43.4-10]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> PB1908 -- STRING overlap: a SENDING operand (identifier-1)
      *> shares storage with the receiving item (identifier-3).
      *> ISO 14.9.43.4 GR10 / Annex A.2 item 60: the result is
      *> undefined; 4.4 2): a run unit that allows it is conforming.
      *> Documented implementor choice (docs/CONFORMANCE.md D-STR1,
      *> GnuCOBOL 3.2 libcob strings.c cob_string_append moves in
      *> place and reads each sender when its transfer begins): a
      *> sender some earlier transfer stored into is read from the
      *> storage as that transfer left it. Each leg also names the
      *> SNAPSHOT result (every sender read before the first
      *> character moves), which differs.
      *> S1: "XY" fills 1-2; WS-R1(1:2) is then "XY" and fills 3-4;
      *>     WS-R1(3:2) is then "XY" and fills 5-6.
      *>     Result XYXYXYGHIJKL. Snapshot: XYABCDGHIJKL.
      *> S2: the table WS-T holds three X(3) elements, ZZZ except
      *>     WS-TE(2) = YYY; "123" fills WS-TE(1); the sender
      *>     WS-TE(1) is then "123" and fills WS-TE(2).
      *>     Result 123123ZZZ. Snapshot: 123ZZZZZZ.
      *> S3: the numeric DISPLAY item WS-N (123456) is sender and
      *>     receiver; "99" fills 1-2, WS-N is then 993456 and its
      *>     first four characters (9934) fill 3-6; the sender is
      *>     longer than the room left, so GR8's overflow runs ON
      *>     OVERFLOW. Result 999934. Snapshot: 991234.
      *> S4: the group WS-G (eight characters) is the sender and
      *>     its first four characters WS-GA are the receiver; "ab"
      *>     fills WS-GA(1:2), WS-G is then abAABBBB and its first
      *>     two characters (ab) fill WS-GA(3:2); overflow (GR8).
      *>     Result WS-G = ababBBBB. Snapshot: abAABBBB.
      *> S5: ONE sender overlaps the positions its own transfer
      *>     writes: WS-R5(1:6) fills WS-R5 from position 3 (POINTER
      *>     3). The library moves the sender as it stood when that
      *>     transfer began (C memcpy over overlapping storage is
      *>     not a rule of COBOL; glibc agrees); so does WiseOwl.
      *>     Result ABABCDEFIJKL, pointer 09.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1908S1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R1  PIC X(12) VALUE "ABCDEFGHIJKL".
       01 WS-T.
          05 WS-TE PIC X(3) OCCURS 3 VALUE "ZZZ".
       01 WS-I   PIC 9 VALUE 1.
       01 WS-N   PIC 9(6) VALUE 123456.
       01 WS-G.
          05 WS-GA PIC X(4) VALUE "AAAA".
          05 WS-GB PIC X(4) VALUE "BBBB".
       01 WS-R5  PIC X(12) VALUE "ABCDEFGHIJKL".
       01 WS-P   PIC 99 VALUE 3.
       PROCEDURE DIVISION.
           STRING "XY" DELIMITED BY SIZE
                  WS-R1(1:2) DELIMITED BY SIZE
                  WS-R1(3:2) DELIMITED BY SIZE
               INTO WS-R1
           END-STRING
           DISPLAY "S1 [" WS-R1 "]"
           MOVE "YYY" TO WS-TE(2)
           STRING "123" DELIMITED BY SIZE
                  WS-TE(WS-I) DELIMITED BY SIZE
               INTO WS-T
           END-STRING
           DISPLAY "S2 [" WS-T "]"
           STRING "99" DELIMITED BY SIZE
                  WS-N DELIMITED BY SIZE
               INTO WS-N
               ON OVERFLOW DISPLAY "S3 OVERFLOW"
           END-STRING
           DISPLAY "S3 [" WS-N "]"
           STRING "ab" DELIMITED BY SIZE
                  WS-G DELIMITED BY SIZE
               INTO WS-GA
               ON OVERFLOW DISPLAY "S4 OVERFLOW"
           END-STRING
           DISPLAY "S4 [" WS-G "]"
           STRING WS-R5(1:6) DELIMITED BY SIZE
               INTO WS-R5 WITH POINTER WS-P
           END-STRING
           DISPLAY "S5 [" WS-R5 "] P=" WS-P
           GOBACK.
       END PROGRAM PB1908S1.
      *>--- test
      *> id: pb1908_string_function_order
      *> rules: [GR-14.9.49.4-11, GR-14.9.43.4-10]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> PB1908 review R1-1/R1-2 -- a STRING's FUNCTION operand is
      *> identified in statement order whether or not its argument
      *> can share storage with identifier-3.
      *> ISO 14.6.4 7): "the identifiers within a statement are
      *> evaluated in left to right order as the first operation of
      *> the execution of that statement"; 14.9.49.4 GR11 selects
      *> the declarative by the first exception condition in that
      *> order. Every leg fails on BOTH sides: the sending side with
      *> EC-BOUND-REF-MOD (L = 50 into an 8-position item) and the
      *> receiving side with EC-BOUND-SUBSCRIPT (I = 9 into OCCURS
      *> 3), so the declarative that runs names the side the
      *> statement evaluates first: the sender, every time.
      *> 14.9.43.4 GR10 (Annex A.2 item 60) leaves a sender sharing
      *> identifier-3's storage undefined; it does not reach a
      *> first sending (no transfer has stored before it), a
      *> LINKAGE argument the caller keeps disjoint (F2, F3, F5) or
      *> a function over working storage (F1, F4), so none of them
      *> may change the order.
      *> F1 UPPER-CASE(WX(1:L))    working storage argument
      *> F2 UPPER-CASE(LK-X(1:L))  LINKAGE argument (may share)
      *> F3 LK-X(1:L)              LINKAGE field, no function
      *> F4 UPPER-CASE(WX)(1:L)    reference-modified result
      *> F5 DELIMITED BY UPPER-CASE(LK-X(1:L))   a delimiter
      *> F6, F7 the same function as a LATER sending into WR, which
      *>    keeps "........": the sender is identified before any
      *>    character moves, so the failed sending interrupts the
      *>    statement before "XY" is transferred (F6 LINKAGE
      *>    argument, F7 reference-modified result).
      *> V  in range, the functions give the same values: T(2) is
      *>    ABC and T(3) is xABC (a later sending reads LK-X at
      *>    its transfer, unchanged by the earlier ones).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1908FO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X  PIC X(8) VALUE "abcdefgh".
       PROCEDURE DIVISION.
           CALL "PB1908FOS" USING X
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1908FOS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB.
          05 T PIC X(4) OCCURS 3 TIMES.
       01 WX PIC X(8) VALUE "abcdefgh".
       01 I  PIC 99 VALUE 9.
       01 L  PIC 99 VALUE 50.
       01 WR PIC X(8) VALUE "........".
       LINKAGE SECTION.
       01 LK-X PIC X(8).
       PROCEDURE DIVISION USING LK-X.
       DECLARATIVES.
       D-SUB SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       D-SUB-P.
           DISPLAY "  EC-BOUND-SUBSCRIPT"
           RESUME AT NEXT STATEMENT.
       D-REF SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-REF-MOD.
       D-REF-P.
           DISPLAY "  EC-BOUND-REF-MOD"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           >>TURN EC-BOUND CHECKING ON
           DISPLAY "F1 STRING UPPER-CASE(WX(1:L)) INTO T(I)"
           STRING FUNCTION UPPER-CASE(WX(1:L)) DELIMITED BY SIZE
               INTO T(I)
           DISPLAY "F2 STRING UPPER-CASE(LK-X(1:L)) INTO T(I)"
           STRING FUNCTION UPPER-CASE(LK-X(1:L)) DELIMITED BY SIZE
               INTO T(I)
           DISPLAY "F3 STRING LK-X(1:L) INTO T(I)"
           STRING LK-X(1:L) DELIMITED BY SIZE INTO T(I)
           DISPLAY "F4 STRING UPPER-CASE(WX)(1:L) INTO T(I)"
           STRING FUNCTION UPPER-CASE(WX)(1:L) DELIMITED BY SIZE
               INTO T(I)
           DISPLAY "F5 STRING LK-X DELIMITED BY UPPER-CASE(LK-X(1:L))"
           STRING LK-X DELIMITED BY FUNCTION UPPER-CASE(LK-X(1:L))
               INTO T(I)
           DISPLAY "F6 STRING XY UPPER-CASE(LK-X(1:L)) INTO WR"
           STRING "XY" DELIMITED BY SIZE
                  FUNCTION UPPER-CASE(LK-X(1:L)) DELIMITED BY SIZE
               INTO WR
           DISPLAY "  WR=[" WR "]"
           DISPLAY "F7 STRING XY UPPER-CASE(WX)(1:L) INTO WR"
           STRING "XY" DELIMITED BY SIZE
                  FUNCTION UPPER-CASE(WX)(1:L) DELIMITED BY SIZE
               INTO WR
           DISPLAY "  WR=[" WR "]"
           MOVE SPACES TO TB
           MOVE 2 TO I
           MOVE 3 TO L
           STRING FUNCTION UPPER-CASE(LK-X(1:L)) DELIMITED BY SIZE
               INTO T(I)
           STRING "x" DELIMITED BY SIZE
                  FUNCTION UPPER-CASE(LK-X(1:L)) DELIMITED BY SIZE
               INTO T(3)
           DISPLAY "V [" T(2) "] [" T(3) "]"
           GOBACK.
       END PROGRAM PB1908FOS.
       END PROGRAM PB1908FO.
      *>--- test
      *> id: pb3228_string_group_usage_controls
      *> rules: [SR-14.9.43.3-1]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB3228 - THE POSITIVE CONTROL for the three bit-group refusals (pb3228-string-bit-group-*). A
      *> refusal's failure mode is reaching source the rule ADMITS, so each group STRING admits is written here.
      *>
      *> ISO 14.9.43.3 SR1: "all identifiers, except identifier-4, shall be described implicitly or explicitly as
      *> usage display or national."
      *>   AG  an alphanumeric group item: ISO 8.5.2.1 "An alphanumeric group item is treated as though it had a
      *>       usage of display" - admitted as identifier-1.
      *>   NG  a GROUP-USAGE NATIONAL group: 13.18.29.4 GR2 b) treats it as an elementary item of usage national,
      *>       so it is admitted with a national identifier-3 (SR1's second sentence: if any is national, all
      *>       are).
      *> ISO 14.9.43.4 GR3 a): the characters are transferred as alphanumeric-to-alphanumeric (national to
      *> national) moves do, with no space filling.
      *>   L1 STRING AG DELIMITED BY SIZE INTO AR: AR = "ABCD" (the rest keeps its VALUE spaces).
      *>   L2 STRING NG DELIMITED BY SIZE INTO NR: NR holds the national characters of NG, so NR = NG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3228P1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AG.
          05 A1 PIC X(2) VALUE "AB".
          05 A2 PIC X(2) VALUE "CD".
       01 AR PIC X(8) VALUE SPACES.
       01 NG GROUP-USAGE NATIONAL.
          05 N1 PIC N(1) VALUE N"X".
          05 N2 PIC N(1) VALUE N"Y".
       01 NR PIC N(4) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN.
           STRING AG DELIMITED BY SIZE INTO AR
           DISPLAY "L1 [" AR "]"
           STRING NG DELIMITED BY SIZE INTO NR
           IF NR(1:2) = N"XY"
               DISPLAY "L2 national group sent"
           ELSE
               DISPLAY "L2 WRONG"
           END-IF
           GOBACK.
       END PROGRAM PB3228P1.
      *>--- test
      *> id: pb3665_string_function_usage_controls
      *> rules: [SR-14.9.43.3-1]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB3665 - THE POSITIVE CONTROL for the pb3665-string-*-function-* refusals. A refusal's failure
      *> mode is reaching source the rule ADMITS, so each function STRING admits is written here.
      *>
      *> ISO 14.9.43.3 SR1: "all identifiers, except identifier-4, shall be described implicitly or explicitly as
      *> usage display or national." ISO 15.2 1): "Alphanumeric functions have an implicit usage display", so an
      *> alphanumeric function-identifier (8.4.3.2.1: "the unique data item that results from the evaluation of a
      *> function") is admitted as identifier-1 and as identifier-2.
      *>   L1 STRING FUNCTION UPPER-CASE(W) DELIMITED BY SIZE INTO A: A = "HELLO" (the rest keeps its VALUE spaces,
      *>      14.9.43.4 GR3 a)).
      *>   L2 STRING FUNCTION LOWER-CASE("AB") FUNCTION UPPER-CASE(W) DELIMITED BY SIZE INTO B: two function senders
      *>      in one run, "ab" then "HELLO" (14.9.43.4 GR3 a)).
      *>   L3 STRING W DELIMITED BY FUNCTION UPPER-CASE("L") INTO C: "hello" holds no upper-case "L", so the whole
      *>      sender transfers.
      *>   L4 STRING W DELIMITED BY FUNCTION LOWER-CASE("L") INTO D: the delimiter is "l", so "he" transfers
      *>      (14.9.43.4 GR3 b)).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3665SC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(5) VALUE "hello".
       01 A PIC X(8) VALUE SPACES.
       01 B PIC X(8) VALUE SPACES.
       01 C PIC X(8) VALUE SPACES.
       01 D PIC X(8) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN.
           STRING FUNCTION UPPER-CASE(W) DELIMITED BY SIZE INTO A.
           DISPLAY "L1 [" A "]".
           STRING FUNCTION LOWER-CASE("AB") FUNCTION UPPER-CASE(W)
               DELIMITED BY SIZE INTO B.
           DISPLAY "L2 [" B "]".
           STRING W DELIMITED BY FUNCTION UPPER-CASE("L") INTO C.
           DISPLAY "L3 [" C "]".
           STRING W DELIMITED BY FUNCTION LOWER-CASE("L") INTO D.
           DISPLAY "L4 [" D "]".
           EXIT PROGRAM.
       END PROGRAM PB3665SC.
      *>--- test
      *> id: pb6073-string-alphabetic-sender
      *> rules: [SR-14.9.43.3-1]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB6073 - §2023:14.9.43.3 SR1: "all identifiers, except
      *>   identifier-4, shall be described implicitly or explicitly as
      *>   usage display or national" (§2002:14.8.39.2 SR1 likewise).
      *>   The rule is about USAGE, not category: SR8 even admits an
      *>   elementary numeric integer sender. TV is PIC A, usage
      *>   display, so it is a legal sending operand at every edition
      *>   (UNSTRING's SR2 differs: it names the category, so a PIC A
      *>   sender is refused there from COBOL-2014 on, see
      *>   pb5615-alphabetic-operands-refused). STRING moves ABC to
      *>   OUT, whose remaining positions are unchanged.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6073S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TV  PIC A(3) VALUE "ABC".
       01  OUT PIC X(5) VALUE "-----".
       PROCEDURE DIVISION.
       MAIN-P.
           STRING TV DELIMITED BY SIZE INTO OUT
           DISPLAY OUT
           GOBACK.
       END PROGRAM PB6073S.
      *>--- test
      *> id: pb664_string_operand_screen
      *> rules: [SR-14.9.43.3-1, GR-14.9.43.4-5, GR-14.9.43.4-6]
      *> accept: [85, 2002]
      *>---
      *> kb/Work PB664 - THE POSITIVE CONTROL FOR ISO 14.9.43.3 SR1 AND 14.9.48.3 SR2.  The fix those rules
      *> needed is a REJECTION (a class-pointer / COMP / index / numeric-literal operand of STRING or UNSTRING
      *> was accepted and rendered the CLR carrier's type name), and the failure mode of a rejection is that it
      *> reaches source the rule ADMITS.  Every leg below is a spelling the rules admit, and each one names the
      *> clause that admits it.
      *>
      *> ISO 14.9.43.3 SR1 - "All literals shall be described as alphanumeric, boolean, or national literals,
      *>   and all identifiers, EXCEPT identifier-4, shall be described implicitly or explicitly as usage
      *>   display or national."  Identifier-4 is the WITH POINTER item: leg 1 makes it USAGE BINARY on purpose,
      *>   so the exemption is WITNESSED rather than assumed - a screen that over-reached would reject leg 1.
      *> ISO 14.9.43.3 SR7 - identifier-4 "shall be described as an elementary numeric integer data item of
      *>   sufficient size to contain a value equal to 1 plus the size of the data item referenced by
      *>   identifier-3"; PIC 9(4) COMP is one.
      *> ISO 14.9.43.3 SR8 - "Where identifier-1 or identifier-2 is an elementary numeric data item, it shall be
      *>   described as an integer without the symbol 'P' in its picture character-string" - so a usage-DISPLAY
      *>   numeric sender (leg 2) is admitted by SR1 and constrained by SR8, never refused.
      *> ISO 14.9.43.4 GR3 a) - the characters are transferred "in accordance with the MOVE statement rules for
      *>   alphanumeric-to-alphanumeric moves ... except that no space filling is provided"; b) transfer stops
      *>   at the delimiter and "the character(s) specified by literal-2 ... are not transferred".
      *> ISO 14.9.43.4 GR6 - identifier-4 "was increased by one prior to the move of the next character".
      *> ISO 14.9.48.3 SR2 - "Identifier-1, identifier-2, identifier-3, and identifier-5 shall reference data
      *>   items of category alphanumeric or national" - leg 5's sender and delimiter are both alphanumeric.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC:
      *>   L1  A4 = "AB C" delimited by D1 (one space): "AB" lands at position 1 and identifier-4 ends at
      *>       1 + 2 = 3, so OUT1 = "AB" + 28 spaces and PTR4 = 0003.
      *>   L2  a usage-display NUMERIC sender, DELIMITED BY SIZE: its three digit characters, OUT1 = "123".
      *>   L3  a GROUP sender - usage is an elementary property, so SR1's usage test does not reach it and the
      *>       group's own characters go: OUT1 = "XYZ9".
      *>   L4  a NUMERIC-EDITED sender, usage display: its edited image (13.18.63.3 SR7 gives PIC ZZ9
      *>       the image " 42" as the programmer wrote it), so OUT1 = " 42".  SR5 bars an edited item only as identifier-3.
      *>   L5  UNSTRING "AB C" delimited by " " into two PIC X(4) receivers: "AB  " and "C   ".
      *>
      *> EDITIONS: STRING and UNSTRING are complete at COBOL-85 and SR1/SR2 are unchanged since, so this file
      *> lives at the introducing edition and the corpus keeps ONE copy.  The negatives are
      *> conformance-suite/cases/14.9.43-STRING/pb664-string-sender-usage, -string-numeric-literal (both reject at every
      *> edition) and -string-sender-pointer, -unstring-sender-pointer (2002+, where USAGE POINTER exists).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB664POS85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A4   PIC X(4) VALUE "AB C".
       01 D1   PIC X(1) VALUE " ".
       01 N3   PIC 9(3) VALUE 123.
       01 G1.
          05 G1A PIC X(2) VALUE "XY".
          05 G1B PIC X(2) VALUE "Z9".
       01 E1   PIC ZZ9 VALUE " 42".
       01 PTR4 PIC 9(4) COMP VALUE 1.
       01 OUT1 PIC X(30).
       01 OUT2 PIC X(4).
       01 OUT3 PIC X(4).
       01  PTR4-E PIC ZZZ9.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           MOVE SPACES TO OUT1
           STRING A4 DELIMITED BY D1 INTO OUT1 WITH POINTER PTR4
           MOVE PTR4 TO PTR4-E
           DISPLAY "L1=[" OUT1 "] " PTR4-E
           MOVE SPACES TO OUT1
           STRING N3 DELIMITED BY SIZE INTO OUT1
           DISPLAY "L2=[" OUT1 "]"
           MOVE SPACES TO OUT1
           STRING G1 DELIMITED BY SIZE INTO OUT1
           DISPLAY "L3=[" OUT1 "]"
           MOVE SPACES TO OUT1
           STRING E1 DELIMITED BY SIZE INTO OUT1
           DISPLAY "L4=[" OUT1 "]"
           UNSTRING A4 DELIMITED BY " " INTO OUT2 OUT3
           DISPLAY "L5=[" OUT2 "][" OUT3 "]"
           EXIT PROGRAM.
       END PROGRAM PB664POS85.
      *>--- test
      *> id: l1c31_string_operand_roles
      *> rules: [SR-14.9.43.3-10]
      *> accept: [85, 2002]
      *>---
      *> ISO §2023:14.9.43.3 SR10 — literal-1/identifier-1 send, identifier-3
      *> receives.
      *> Rule: "Literal-1 or the data item referenced by identifier-1 is
      *> the sending operand. The data item referenced by identifier-3
      *> is the receiving operand."
      *> cite.py --check 14.9.43.3 "Literal-1 or the data item
      *>   referenced by identifier-1 is the sending operand."
      *>   -> OK  §2023:14.9.43.3 SR10  (Syntax rules)
      *> Supporting: §2023:14.9.43.4 GR3a (characters go FROM the sending
      *> operand TO identifier-3), GR7 (only the referenced portion of
      *> identifier-3 changes).
      *> SND (identifier-1) = "ABCD", RCV (identifier-3) = 8 '-'.
      *> T1  STRING SND "XY" DELIMITED BY SIZE INTO RCV
      *>     sending operands SND then literal "XY" -> RCV receives
      *>     ABCD then XY in positions 1-6, 7-8 unchanged: ABCDXY--;
      *>     SND, a sending operand, is not changed: ABCD.
      *> T2  STRING RCV DELIMITED BY "-" INTO SND
      *>     roles follow position, not declaration: RCV now SENDS,
      *>     delimited at its first '-' (position 7). SND is first set
      *>     to "wxyz"; "ABCDXY" is transferred into SND (4 chars) until
      *>     SND is full: SND = ABCD. RCV, now the sending operand, is
      *>     unchanged: ABCDXY--.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C31B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SND PIC X(4) VALUE "ABCD".
       01 RCV PIC X(8) VALUE ALL "-".
       PROCEDURE DIVISION.
       MAIN-PARA.
           STRING SND "XY" DELIMITED BY SIZE INTO RCV.
           DISPLAY "T1 SND=" SND " RCV=" RCV.
           MOVE "wxyz" TO SND.
           STRING RCV DELIMITED BY "-" INTO SND.
           DISPLAY "T2 SND=" SND " RCV=" RCV.
           EXIT PROGRAM.
       END PROGRAM L1C31B.
      *>--- test
      *> id: pb1180-string-all-figurative-sender
      *> rules: [SR-14.9.43.3-2]
      *> portable: unverified
      *>---
      *> ISO 14.9.43.3 SR2 (kb/Work PB1180): "Literal-1 or literal-2 shall not be a figurative constant that begins with
      *> the word ALL." `ALL ZEROES` begins with ALL; the figurative's binder arm dropped the word, so the program
      *> compiled and moved ONE '0' ([0........ ]). The STRING sender, the STRING delimiter and UNSTRING's delimiter
      *> now ask the written operand's first token (StringUnstringOperandScreenTests holds every position).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1180NALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OUT1 PIC X(10) VALUE ".........".
       PROCEDURE DIVISION.
       MAIN.
           STRING ALL ZEROES DELIMITED BY SIZE INTO OUT1
           STOP RUN.
