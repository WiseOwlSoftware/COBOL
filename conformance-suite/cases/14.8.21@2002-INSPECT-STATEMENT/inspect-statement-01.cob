      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-inspect-cd-operands
      *> rules: [2002-FMT-14.8.21.1, 2002-GR-14.8.21.3-3, 2002-GR-14.8.21.3-4, 2002-GR-14.8.21.3-11, 2002-GR-14.8.21.3-16]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> INSPECT whose identifier-1 and identifier-3..7 are items of an
      *> output CD's record (§2002:A.1.2.2 SR8, SR9; VALUE clauses there
      *> take effect, §2002:13.16.61.3 GR4); counters are in
      *> working-storage (GR12). The facility draws COBOL0903. The F
      *> lines use working-storage operands and literals. Every
      *> cite.py --check here is OK.
      *> §2002:14.8.21.1 - all four formats and every phrase shape:
      *>   tallying ALL/LEADING lists and CHARACTERS with
      *>   after-before (F1, F5, T1), several counters (F1, F5),
      *>   AFTER and BEFORE both on one operand, in either order
      *>   (F7; the after-before-phrase is a double-bar choice on
      *>   the printed page 462), replacing CHARACTERS/ALL/LEADING/
      *>   FIRST lists (F2, F6, F8 LEADING list of two, F9 FIRST
      *>   list of two, R1, R2), format 3 (F3, T2), format 4 with
      *>   literals (F4) and identifiers (R1). Fails if a granted
      *>   shape is refused.
      *> §2002:14.8.21.3 GR4 - identifier-3/4/5/6/7 stand for
      *>   literal-1/2/3/4/5 (T1, T2, R1, R2 use CD items IA IB IC ID
      *>   IZ ISTAR I6 I7 in every slot).
      *> §2002:14.8.21.3 GR11 - a ALL, b LEADING anchored at the first
      *>   eligible cycle (T1 C4 after IB = 2, C5 LEADING IB = 0, F5
      *>   K4 = 1 not 2), c CHARACTERS (T1 C3, N1 C8).
      *> §2002:14.8.21.3 GR16 - a CHARACTERS (R1 S3), b ALL (R2 S6),
      *>   c LEADING (R1 S5, R2 S8 anchored after IC), d FIRST, the
      *>   leftmost (R1 S2, R2 S7 after IB, F6 each FIRST operand,
      *>   F9 two FIRST operands of the SAME value: '12BAAC').
      *>   c again: F8 LEADING "B" is first eligible at 1, no B
      *>   there, so the B's stay: '11BBC'.
      *> §2002:14.8.21.3 GR3 - a alphabetic, boolean, national (A1);
      *>   b unsigned display numeric, numeric-edited, alphanumeric-
      *>   edited inspected as alphanumeric (N2); c national-edited
      *>   inspected as national (A2: NX 'AB CD' -> 'AB-CD', 1 space
      *>   tallied); d signed numeric inspected as unsigned of the
      *>   length without a separate sign, sign kept (N1: NS embedded
      *>   sign; NL leading separate: 3 characters, no '-' found).
      *>   c/d with usage national numeric items (A3): NN 9(4) and
      *>   N1/N7 9 are class numeric, so SR4 does not apply; NN is
      *>   inspected as national (2 ones, 7207) and signed SN keeps
      *>   its sign (-7207).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2INS11.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CTRS.
          05 CT PIC 99 OCCURS 16 VALUE 0.
       01 K1 PIC 99 VALUE 0.
       01 K2 PIC 99 VALUE 0.
       01 K3 PIC 99 VALUE 0.
       01 K4 PIC 99 VALUE 0.
       01 T  PIC X(12) VALUE "ABCABCABCXYZ".
       01 U  PIC X(8) VALUE "ABACADAB".
       01 U2 PIC X(8) VALUE "ABACADAB".
       01 W-NS PIC -9(4).
       01 W-NL PIC -9(3).
       01 W-NX PIC X(2).
       01 W-SN PIC X(2).
       01 W-NN PIC 9(4).
       01 K5 PIC 99 VALUE 0.
       01 K6 PIC 99 VALUE 0.
       01 TB PIC X(12) VALUE "ABCABCABCXYZ".
       01 LB PIC X(5) VALUE "AABBC".
       01 UF PIC X(6) VALUE "AABAAC".
       COMMUNICATION SECTION.
       CD CDO FOR OUTPUT.
       01 CR.
          05 S1 PIC X(10) VALUE "AABAACAADA".
          05 S2 PIC X(10) VALUE "AABAACAADA".
          05 S3 PIC X(10) VALUE "AABAACAADA".
          05 S4 PIC X(10) VALUE "AABAACAADA".
          05 S5 PIC X(10) VALUE "AABAACAADA".
          05 S6 PIC X(10) VALUE "AABAACAADA".
          05 S7 PIC X(10) VALUE "AABAACAADA".
          05 S8 PIC X(10) VALUE "AABAACAADA".
          05 S9 PIC X(10) VALUE "AABAACAADA".
          05 IA PIC X VALUE "A".
          05 IB PIC X VALUE "B".
          05 IC PIC X VALUE "C".
          05 ID PIC X VALUE "D".
          05 IZ PIC X VALUE "Z".
          05 ISTAR PIC X VALUE "*".
          05 I6 PIC X(3) VALUE "ABC".
          05 I7 PIC X(3) VALUE "xyz".
          05 NS PIC S9(4) VALUE -1201.
          05 NL PIC S9(3) SIGN LEADING SEPARATE VALUE -102.
          05 NU PIC 9(5) VALUE 10203.
          05 NE PIC ZZ9.99.
          05 AE PIC XXBXX.
          05 AL PIC A(4) VALUE "ABBA".
          05 BO PIC 1(4) VALUE B"1010".
          05 NA PIC N(4) VALUE N"ABBA".
          05 NX PIC NNBNN.
          05 NN PIC 9(4) USAGE NATIONAL VALUE 1201.
          05 SN PIC S9(4) USAGE NATIONAL VALUE -1201.
          05 N1 PIC 9 USAGE NATIONAL VALUE 1.
          05 N7 PIC 9 USAGE NATIONAL VALUE 7.
       PROCEDURE DIVISION.
       MAIN.
           INSPECT S1 TALLYING CT (1) FOR LEADING IA
           INSPECT S1 TALLYING CT (2) FOR ALL IA AFTER INITIAL IB
           INSPECT S1 TALLYING CT (3) FOR CHARACTERS BEFORE INITIAL IC
           INSPECT S1 TALLYING CT (4) FOR LEADING IA AFTER INITIAL IB
           INSPECT S1 TALLYING CT (5) FOR LEADING IB
           INSPECT S1 TALLYING CT (6) FOR ALL IA AFTER INITIAL IZ
           DISPLAY "T1 " CT (1) " " CT (2) " " CT (3) " " CT (4) " "
               CT (5) " " CT (6)
           INSPECT S9 TALLYING CT (7) FOR ALL IB
               REPLACING ALL IB BY ISTAR
           DISPLAY "T2 " CT (7) " " S9
           INSPECT S2 REPLACING FIRST IA BY IZ
           INSPECT S3 REPLACING CHARACTERS BY ISTAR BEFORE INITIAL IC
           INSPECT S4 CONVERTING I6 TO I7 AFTER INITIAL ID
           INSPECT S5 REPLACING LEADING IA BY IZ
           DISPLAY "R1 " S2 " " S3 " " S4 " " S5
           INSPECT S6 REPLACING ALL IA BY IZ
           INSPECT S7 REPLACING FIRST IA BY IZ AFTER INITIAL IB
           INSPECT S8 REPLACING LEADING IA BY IZ AFTER INITIAL IC
           DISPLAY "R2 " S6 " " S7 " " S8
           INSPECT NS TALLYING CT (8) FOR ALL "1"
           INSPECT NS REPLACING ALL "1" BY "7"
           MOVE NS TO W-NS
           INSPECT NL TALLYING CT (9) FOR CHARACTERS
           INSPECT NL TALLYING CT (10) FOR ALL "-"
           INSPECT NL REPLACING ALL "0" BY "9"
           MOVE NL TO W-NL
           DISPLAY "N1 " CT (8) " " W-NS " " CT (9) " " CT (10) " "
               W-NL
           MOVE 12.5 TO NE
           MOVE "ABCD" TO AE
           INSPECT NU REPLACING ALL "0" BY "5"
           INSPECT NE TALLYING CT (11) FOR ALL " "
               REPLACING ALL "." BY ","
           INSPECT AE REPLACING ALL " " BY "-"
           DISPLAY "N2 " NU " " CT (11) " [" NE "] [" AE "]"
           INSPECT AL TALLYING CT (12) FOR ALL "B"
           INSPECT BO TALLYING CT (13) FOR ALL B"1"
           INSPECT BO REPLACING ALL B"0" BY B"1"
           INSPECT NA TALLYING CT (14) FOR ALL N"B"
           DISPLAY "A1 " CT (12) " " CT (13) " " BO " " CT (14)
           MOVE N"ABCD" TO NX
           INSPECT NX TALLYING CT (15) FOR ALL N" "
               REPLACING ALL N" " BY N"-"
           MOVE "NO" TO W-NX
           IF NX = N"AB-CD" MOVE "OK" TO W-NX END-IF
           DISPLAY "A2 " CT (15) " " W-NX
           INSPECT NN TALLYING CT (16) FOR ALL N1
           INSPECT NN REPLACING ALL N1 BY N7
           MOVE NN TO W-NN
           INSPECT SN REPLACING ALL N1 BY N7
           MOVE "NO" TO W-SN
           IF SN = -7207 MOVE "OK" TO W-SN END-IF
           DISPLAY "A3 " CT (16) " " W-NN " " W-SN
           INSPECT T TALLYING K1 FOR ALL "ABC" BEFORE INITIAL "X"
                              K2 FOR CHARACTERS AFTER INITIAL "C"
                                     LEADING "A"
           DISPLAY "F1 " K1 " " K2
           INSPECT T REPLACING CHARACTERS BY "-" AFTER INITIAL "Y"
                               ALL "A" BY "a"
                               LEADING "a" BY "b"
                               FIRST "C" BY "c" BEFORE INITIAL "Z"
           DISPLAY "F2 " T
           MOVE 0 TO K1
           INSPECT T TALLYING K1 FOR ALL "B"
                     REPLACING ALL "B" BY "8"
           DISPLAY "F3 " K1 " " T
           INSPECT T CONVERTING "abc" TO "XYZ" BEFORE INITIAL "-"
           DISPLAY "F4 " T
           INSPECT U TALLYING K3 FOR ALL "B" "C"
                              K4 FOR LEADING "A" "D"
           DISPLAY "F5 " K3 " " K4
           INSPECT U2 REPLACING ALL "A" BY "1" "B" BY "2"
                                FIRST "C" BY "3" "D" BY "4"
           DISPLAY "F6 " U2
           INSPECT TB TALLYING K5 FOR ALL "A" AFTER INITIAL "B"
                                             BEFORE INITIAL "X"
                               K6 FOR CHARACTERS BEFORE INITIAL "B"
                                                 AFTER INITIAL "Y"
           DISPLAY "F7 " K5 " " K6
           INSPECT LB REPLACING LEADING "A" BY "1" "B" BY "2"
           DISPLAY "F8 " LB
           INSPECT UF REPLACING FIRST "A" BY "1" "A" BY "2"
           DISPLAY "F9 " UF
           GOBACK.
       END PROGRAM G2INS11.
      *>--- test
      *> id: g2-inspect-length-and-scan
      *> rules: [2002-GR-14.8.21.3-1, 2002-GR-14.8.21.3-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.21.3 GR1 - "For the purpose of determining its
      *> length, identifier-1 is treated as if it were a sending data
      *> item. If the data item referenced by identifier-1 is a
      *> zero-length item, execution of the INSPECT statement terminates
      *> immediately."
      *> §2002:14.8.21.3 GR2 - inspection "begins at the leftmost
      *> character position of the data item referenced by
      *> identifier-1, regardless of its class, and proceeds from left
      *> to right to the rightmost character position" (2002 has no
      *> BACKWARD phrase). Every cite.py --check here is OK.
      *> DERIVATION.
      *>  GR1, zero length. G's ODO object N lies outside G, so at N=0
      *>   G "is a zero-length item" (§2002:13.16.36.3 GR8a). A format 3
      *>   TALLYING/REPLACING CHARACTERS over G terminates at once: T
      *>   stays at its preset 05 and nothing is replaced  -> Z1=05 []
      *>  GR1 control: N=2, G="AB": the same statement now tallies 2
      *>   characters (GR11c) and replaces both (GR16a)  -> Z2=07 [ZZ]
      *>  GR1, sending length. H's ODO object HC lies inside H; a
      *>   sending operand uses only the current extent, a receiving
      *>   one "the maximum length of the group" (§2002:13.16.36.3
      *>   GR8b). The leg is format 3, where identifier-1 is also a
      *>   receiving operand (SR8 makes it sending in format 1 only),
      *>   so only GR1 gives the sending length. Storage "5AAAAA",
      *>   then HC=2: as a sending item H is "2AA", so ALL "A" tallies
      *>   2 and replaces those 2 (GR18), and HE(3..5) stay "A"; shown
      *>   after HC=5 again. The receiving maximum "2AAAAA" would give
      *>   [5BBBBB]                                -> S1=02 [5BBAAA]
      *>  GR2, BEFORE boundary from the left: "A12C21D12EF" CHARACTERS
      *>   BEFORE INITIAL "12": the first "12" scanning left to right
      *>   is at 2-3 (§2002:14.8.21.3 GR8b "from its leftmost character
      *>   position up to, but not including, the first occurrence of
      *>   literal-2"), so one character (a right-to-left scan would
      *>   find the "12" at 8-9 first and count 2)          -> L1=01
      *>  GR2, FIRST from the left: "AAAA" REPLACING FIRST "AA" BY "XY"
      *>   (GR16d the leftmost occurrence)                  -> L2=[XYAA]
      *>  GR2 with AFTER, format 3 (GR18 tally then replace): "ABABA"
      *>   TALLYING ALL "AB": matches at 1-2 and 3-4 (GR7c) -> 02;
      *>   REPLACING FIRST "A" BY "Q" AFTER INITIAL "B": the first "B"
      *>   is at 2, region 3-5 (§2002:14.8.21.3 GR8), leftmost "A" in
      *>   it is at 3                                 -> L3=02 [ABQBA]
      *>  GR2, LEADING from the left: "AABA" TALLYING LEADING "A": the
      *>   leading run starts at position 1                 -> L4=02
      *> A leg fails if a zero-length item is inspected, if the length
      *> of H is taken as a receiving item's, or if any scan starts
      *> anywhere but the leftmost position.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2INS05.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N  PIC 9 VALUE 0.
       01  T  PIC 99 VALUE 5.
       01  G.
           05 E PIC X OCCURS 0 TO 5 TIMES DEPENDING ON N.
       01  H.
           05 HC PIC 9.
           05 HE PIC X OCCURS 1 TO 5 TIMES DEPENDING ON HC.
       01  I  PIC 9.
       01  S1 PIC X(11) VALUE "A12C21D12EF".
       01  S2 PIC X(4) VALUE "AAAA".
       01  S3 PIC X(5) VALUE "ABABA".
       01  S4 PIC X(4) VALUE "AABA".
       01  T1 PIC 99 VALUE 0.
       01  T3 PIC 99 VALUE 0.
       01  T4 PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT G TALLYING T FOR CHARACTERS
                   REPLACING CHARACTERS BY "Z".
           DISPLAY "Z1=" T " [" G "]".
           MOVE 2 TO N.
           MOVE "AB" TO G.
           INSPECT G TALLYING T FOR CHARACTERS
                   REPLACING CHARACTERS BY "Z".
           DISPLAY "Z2=" T " [" G "]".
           MOVE 5 TO HC.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
               MOVE "A" TO HE(I)
           END-PERFORM.
           MOVE 2 TO HC.
           MOVE 0 TO T.
           INSPECT H TALLYING T FOR ALL "A"
                   REPLACING ALL "A" BY "B".
           MOVE 5 TO HC.
           DISPLAY "S1=" T " [" H "]".
           INSPECT S1 TALLYING T1 FOR CHARACTERS BEFORE INITIAL "12".
           DISPLAY "L1=" T1.
           INSPECT S2 REPLACING FIRST "AA" BY "XY".
           DISPLAY "L2=[" S2 "]".
           INSPECT S3 TALLYING T3 FOR ALL "AB"
                   REPLACING FIRST "A" BY "Q" AFTER INITIAL "B".
           DISPLAY "L3=" T3 " [" S3 "]".
           INSPECT S4 TALLYING T4 FOR LEADING "A".
           DISPLAY "L4=" T4.
           GOBACK.
       END PROGRAM G2INS05.
      *>--- test
      *> id: g2-inspect-tally-counter-overlap
      *> rules: [2002-GR-14.8.21.3-12]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.21.3 GR12 - a TALLYING counter (identifier-2) that
      *> occupies the storage of identifier-1, identifier-3 or
      *> identifier-4: "the result of the execution of this statement is
      *> undefined" (also §2002:B.2 item 22d), and §2002:3.3:
      *> "A COBOL run unit that allows these situations to happen is a
      *> conforming run unit"). The overlap lines D1-D5, RM, F3A-F3C pin
      *> the
      *> DOCUMENTED IMPLEMENTOR CHOICE docs/conformance/3.1/D-INS1 and
      *> D-INS2 (kb/Work PB1907), not a value the 2002 text gives; the
      *> controls C1 and C2 overlap nothing and are defined by
      *> §2002:14.8.21.3 GR7 (operands in order at each position) and
      *> GR11, and the format 3 legs by GR18 (two successive
      *> statements).
      *> Why it can fail: a counter store not seen by a later operand of
      *> the same statement, a format 3 replacing half that reads the
      *> image from before the tallying half, or a non-overlapping pair
      *> run as separate passes (C1 would be 02,00).
      *> The program is the 2023 twin's two pb1907 cases merged; the
      *> format 3 case's T, C and S2 are renamed T9, C9 and S3.
      *> EXPECTED:
      *>   D1  G1 = T(0)+"AAAAA", TALLYING T FOR ALL "A": one operand,
      *>       its count (5) is stored after the scan        [5AAAAA]
      *>   D2  G2 = T(0)+"1A1A1", T FOR ALL "A" T FOR ALL "2": the
      *>       first operand counts two "A" and stores T=2; the second
      *>       sees "21A1A1", counts the "2" in T itself -> T=3
      *>                                                    [31A1A1]
      *>   D3  T3 = "1A2B2", C3 = 1, C3 FOR ALL "A" C3 FOR ALL C3:
      *>       one "A" -> C3=2; the pattern C3 is now "2" and matches
      *>       twice -> C3=4                                    [4]
      *>   D4  one operand, the counter is the INSPECT item: C4 = 11,
      *>       two "1" -> 11+2                                 [13]
      *>   D5  T6 = "AB1AB2", C6 = 1, C6 FOR ALL "A" C6 FOR CHARACTERS
      *>       BEFORE C6: two "A" -> C6=3; BEFORE "3" is absent, so
      *>       the region is the whole image and CHARACTERS counts the
      *>       four characters the "A" operand did not consume
      *>       -> 3+4                                           [7]
      *>   RM  reference-modified: G7 = T(0)+"AA", INSPECT G7(1:3)
      *>       TALLYING T FOR ALL "A" T FOR ALL "2": "0AA" -> T=2,
      *>       then "2AA" -> T=3                              [3AA]
      *>   C1  counters in separate records overlap nothing: the ONE
      *>       cycle of GR7 runs, ALL "BC" is tried first at each
      *>       position and fails, ALL "AB" matches at 1 and 4:
      *>       BC=0 AB=2 (§2002:14.8.21.3 GR7a, 7b)  [00,02]
      *>   C2  the counter is in a REDEFINES of the INSPECT item's
      *>       record, so the compiler cannot prove it disjoint, but
      *>       it sits over a different part: S2RT is S2T, S2D is
      *>       "AAXA". Re-running the cycle changes nothing:
      *>       3 "A" then 1 "X" -> 4                        [4AAXA]
      *> EXPECTED:
      *>   F3A  G5 = T(0)+"AAA", TALLYING T FOR ALL "A" REPLACING ALL
      *>        "A" BY "B": the tally stores T=3 ("3AAA"), the
      *>        replacing half turns "3AAA" into "3BBB"      [3BBB]
      *>   F3B  T9 = "A0A1", C9 = 0, TALLYING C9 FOR ALL "A"
      *>        REPLACING ALL C9 BY "Z": C9 becomes 2 and the replacing
      *>        pattern C9 is
      *>        then "2", which T9 does not contain       [A0A1|2]
      *>   F3C  the counter is in a REDEFINES of identifier-1's
      *>        record, over a different part (S3RT is S3T, the INSPECT
      *>        item is S3D = "AAXA"): the compiler cannot prove that,
      *>        so it re-reads the image; nothing changes. T9=3 and the
      *>        three "A" become "Z"                       [3ZZXZ]
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2INS02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 G1T PIC 9 VALUE 0.
          05 G1D PIC X(5) VALUE "AAAAA".
       01 G2.
          05 G2T PIC 9 VALUE 0.
          05 G2D PIC X(5) VALUE "1A1A1".
       01 T3   PIC X(5) VALUE "1A2B2".
       01 C3   PIC 9 VALUE 1.
       01 C4   PIC 99 VALUE 11.
       01 T6   PIC X(6) VALUE "AB1AB2".
       01 C6   PIC 9 VALUE 1.
       01 G7.
          05 G7T PIC 9 VALUE 0.
          05 G7D PIC X(2) VALUE "AA".
       01 T8   PIC X(6) VALUE "ABCABC".
       01 C8A  PIC 99 VALUE 0.
       01 C8B  PIC 99 VALUE 0.
       01 S2.
          05 S2T PIC 9 VALUE 0.
          05 S2D PIC X(4) VALUE "AAXA".
       01 S2R REDEFINES S2.
          05 S2RT PIC 9.
          05 S2RD PIC X(4).
       01 G5.
          05 G5T PIC 9 VALUE 0.
          05 G5D PIC X(3) VALUE "AAA".
       01 T9    PIC X(4) VALUE "A0A1".
       01 C9    PIC 9 VALUE 0.
       01 S3.
          05 S3T PIC 9 VALUE 0.
          05 S3D PIC X(4) VALUE "AAXA".
       01 S3R REDEFINES S3.
          05 S3RT PIC 9.
          05 S3RD PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           INSPECT G1 TALLYING G1T FOR ALL "A"
           DISPLAY "D1=[" G1 "]"
           INSPECT G2 TALLYING G2T FOR ALL "A" G2T FOR ALL "2"
           DISPLAY "D2=[" G2 "]"
           INSPECT T3 TALLYING C3 FOR ALL "A" C3 FOR ALL C3
           DISPLAY "D3=[" C3 "]"
           INSPECT C4 TALLYING C4 FOR ALL "1"
           DISPLAY "D4=[" C4 "]"
           INSPECT T6 TALLYING C6 FOR ALL "A" C6 FOR CHARACTERS
                      BEFORE C6
           DISPLAY "D5=[" C6 "]"
           INSPECT G7(1:3) TALLYING G7T FOR ALL "A" G7T FOR ALL "2"
           DISPLAY "RM=[" G7 "]"
           INSPECT T8 TALLYING C8A FOR ALL "BC" C8B FOR ALL "AB"
           DISPLAY "C1=[" C8A "," C8B "]"
           INSPECT S2D TALLYING S2RT FOR ALL "A" S2RT FOR ALL "X"
           DISPLAY "C2=[" S2 "]"
           INSPECT G5 TALLYING G5T FOR ALL "A"
                      REPLACING ALL "A" BY "B"
           DISPLAY "F3A=[" G5 "]"
           INSPECT T9 TALLYING C9 FOR ALL "A" REPLACING ALL C9 BY "Z"
           DISPLAY "F3B=[" T9 "|" C9 "]"
           INSPECT S3D TALLYING S3RT FOR ALL "A"
                      REPLACING ALL "A" BY "Z"
           DISPLAY "F3C=[" S3 "]"
           GOBACK.
       END PROGRAM G2INS02.
      *>--- test
      *> id: g2-inspect-replacing-overlap
      *> rules: [2002-GR-14.8.21.3-17]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.21.3 GR17 - identifier-3, identifier-4 or
      *> identifier-5 of a REPLACING occupying the storage of
      *> identifier-1: "the result of the execution of this statement is
      *> undefined" (also §2002:B.2 item 22e, §2002:3.3). Every
      *> line pins the DOCUMENTED IMPLEMENTOR CHOICE
      *> docs/conformance/3.1/D-INS3
      *> (kb/Work PB1907): image and operand values are taken when the
      *> statement starts and stored once at its end. The non-overlap
      *> parts of each line follow §2002:14.8.21.3 GR7, GR8 and GR16.
      *> Why it can fail: an operand that observes a replacement its own
      *> statement made (E1 RR, E3 a moved delimiter, E5 FIRST on a
      *> replaced character).
      *> EXPECTED (X1 = "QS", X2 = "AB", X3 = "AQQA", R4 = "ABAB" with
      *> R4P its characters 3-4, X9 = "AQAB"):
      *>   E1  ALL "Q" BY "R", ALL "S" BY X1(1:1): the replacement
      *>       X1(1:1) is "Q" as read at the start      [RQ]
      *>   E2  ALL X2 BY "BA": the pattern is "AB"      [BA]
      *>   E3  ALL "A" BY "Z", CHARACTERS BY "*" BEFORE X3(1:1): the
      *>       delimiter is "A" as read at the start, its first
      *>       occurrence is position 1, so CHARACTERS has an empty
      *>       region; ALL "A" is unrestricted         [ZQQZ]
      *>   E4  ALL R4P BY "XY": R4P is "AB", both occurrences are
      *>       replaced from the original image       [XYXY]
      *>   E5  ALL "A" BY "B", FIRST "B" BY X9(1:1): "A" -> "B" at 1
      *>       and 3 matching the original; FIRST "B" is the "B" at 4
      *>       of the original, replaced by X9(1:1) read at the start,
      *>       "A"                                    [BQBA]
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2INS03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X1   PIC X(2) VALUE "QS".
       01 X2   PIC X(2) VALUE "AB".
       01 X3   PIC X(4) VALUE "AQQA".
       01 R4.
          05 R4A PIC X(4) VALUE "ABAB".
       01 R4R REDEFINES R4.
          05 FILLER PIC X(2).
          05 R4P PIC X(2).
       01 X9   PIC X(4) VALUE "AQAB".
       PROCEDURE DIVISION.
       MAIN.
           INSPECT X1 REPLACING ALL "Q" BY "R" ALL "S" BY X1(1:1)
           DISPLAY "E1=[" X1 "]"
           INSPECT X2 REPLACING ALL X2 BY "BA"
           DISPLAY "E2=[" X2 "]"
           INSPECT X3 REPLACING ALL "A" BY "Z"
                      CHARACTERS BY "*" BEFORE X3(1:1)
           DISPLAY "E3=[" X3 "]"
           INSPECT R4 REPLACING ALL R4P BY "XY"
           DISPLAY "E4=[" R4 "]"
           INSPECT X9 REPLACING ALL "A" BY "B" FIRST "B" BY X9(1:1)
           DISPLAY "E5=[" X9 "]"
           GOBACK.
       END PROGRAM G2INS03.
      *>--- test
      *> id: g2-inspect-converting-overlap
      *> rules: [2002-GR-14.8.21.3-20]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.21.3 GR20 - identifier-4, identifier-6 or
      *> identifier-7 of a CONVERTING occupying the storage of
      *> identifier-1: "the result of the execution of this statement is
      *> undefined" (also §2002:B.2 item 22f, §2002:3.3). Every
      *> line pins the DOCUMENTED IMPLEMENTOR CHOICE
      *> docs/conformance/3.1/D-INS4
      *> (kb/Work PB1907): the sets and delimiter are taken when the
      *> statement starts; the conversion itself follows
      *> §2002:14.8.21.3 GR19 and GR22 (first occurrence of a repeated
      *> character).
      *> Why it can fail: a set that observes a conversion its own
      *> statement made.
      *> EXPECTED (X5 = "ABCA", X6 = "ABBA", X7 = "ABAB", X8 = "ABBA"):
      *>   F1  CONVERTING X5 TO "WXYZ": the from-set is "ABCA", so
      *>       A->W B->X C->Y, the second A is ignored   [WXYW]
      *>   F2  CONVERTING "AB" TO X6(3:2): the to-set is "BA"
      *>       -> A->B B->A                             [BAAB]
      *>   F3  CONVERTING "AB" TO "BA" AFTER X7(1:1): the delimiter is
      *>       "A", the region starts after the first one: "BAB" ->
      *>       "ABA", so "A" + "ABA"                    [AABA]
      *>   F4  CONVERTING X8(2:2) TO "XY": the from-set is "BB", B->X
      *>                                                [AXXA]
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2INS04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X5   PIC X(4) VALUE "ABCA".
       01 X6   PIC X(4) VALUE "ABBA".
       01 X7   PIC X(4) VALUE "ABAB".
       01 X8   PIC X(4) VALUE "ABBA".
       PROCEDURE DIVISION.
       MAIN.
           INSPECT X5 CONVERTING X5 TO "WXYZ"
           DISPLAY "F1=[" X5 "]"
           INSPECT X6 CONVERTING "AB" TO X6(3:2)
           DISPLAY "F2=[" X6 "]"
           INSPECT X7 CONVERTING "AB" TO "BA" AFTER X7(1:1)
           DISPLAY "F3=[" X7 "]"
           INSPECT X8 CONVERTING X8(2:2) TO "XY"
           DISPLAY "F4=[" X8 "]"
           GOBACK.
       END PROGRAM G2INS04.
      *>--- test
      *> id: g2-inspect-comparison-cycle
      *> rules: [2002-GR-14.8.21.3-7, 2002-GR-14.8.21.3-8]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.21.3 GR7 - the forward comparison cycle of TALLYING
      *> and REPLACING: operands in the order written, left to right
      *> (7a), advance by one when nothing matches (7b), resume right of
      *> a match (7c), stop at the rightmost position (7d), CHARACTERS
      *> as an implied one-character operand (7e); LEADING per GR11b and
      *> FIRST per GR16d.
      *> §2002:14.8.21.3 GR8 - the BEFORE/AFTER regions: no phrase (8a),
      *> BEFORE with and without an occurrence of literal-2 (8b), AFTER
      *> with and without one (8c), and the delimiter's position fixed
      *> before the first cycle.
      *> S = "AABAXBAACABA" (positions 1-12: A A B A X B A A C A B A).
      *> EXPECTED, each derived from the 2002 text:
      *>   C1 ALL "A", no phrase (7a, 8a): A at 1,2,4,7,8,10,12   = 07
      *>   C2 LEADING "A" (GR11b): 1,2 then B at 3 breaks it      = 02
      *>   C3 CHARACTERS BEFORE INITIAL "X" (7e, 8b): X is at 5,
      *>      positions 1-4 each match the implied operand        = 04
      *>   C4 ALL "AB" AFTER INITIAL "X" (8c): region 6-12
      *>      "BAACABA", "AB" only at 10-11                       = 01
      *>   C5/C6 ALL "AA" then ALL "A" (7a order, 7b, 7c, 7d): at 1
      *>      "AA" is tried first and matches 1-2; 4 "A"; 7-8 "AA";
      *>      10 "A"; at 12 "AA" has no second character, "A"
      *>      matches                                    = 02 and 03
      *>   C7 ALL "A" AFTER INITIAL "Q", no Q (8c: never eligible) = 00
      *>   C8 ALL "A" BEFORE INITIAL "Q", no Q (8b: as though no
      *>      BEFORE)                                             = 07
      *>   C9 LEADING "A" AFTER INITIAL "B": first eligible at 4
      *>      (8c), "A" at 4 then X at 5 (GR11b)                  = 01
      *>   T  REPLACING FIRST "A" BY "Z" AFTER INITIAL "B": region
      *>      4-12, its leftmost "A" is 4 (GR16d)       AABZXBAACABA
      *>   U  REPLACING CHARACTERS BY "*" AFTER INITIAL "X" BEFORE
      *>      INITIAL "C": positions 6-8 (7e, 8b, 8c)   AABAX***CABA
      *>   V  "ABABXAB" REPLACING ALL "B" BY "X" BEFORE INITIAL "X":
      *>      the delimiter is the X at 5, fixed before the first
      *>      cycle (8b), so both B at 2 and 4 are replaced even
      *>      though the first replacement writes an X at 2  AXAXXAB
      *>   Z  identifier-4 a zero-length item (8a): ZG is a group
      *>      holding only an OCCURS 0 TO 3 DEPENDING ON ZN table
      *>      with ZN = 0, a zero-length item (§2002:13.16.36.3 GR8);
      *>      passed BY CONTENT its length is its current length
      *>      (§2002:14.7.1.1), so the ANY LENGTH formal P is a
      *>      zero-length item (§2002:13.16.2.3 GR1). ALL "A" AFTER
      *>      INITIAL P and CHARACTERS BEFORE INITIAL P then
      *>      participate as though no phrase were written
      *>                                           Z CZ=07 CY=12 L=0
      *> Why each leg can fail: reversing the operand order gives
      *> C5=00 C6=07; not advancing after a failed cycle or resuming
      *> inside a match changes C5/C6; treating an absent AFTER
      *> delimiter as "no phrase" gives C7=07, an absent BEFORE as
      *> "empty region" gives C8=00; anchoring LEADING at position 1
      *> instead of the first eligible position gives C9=00; FIRST
      *> outside the region gives T=AABAXBAACABA with Z at 1; a
      *> delimiter re-found after a replacement gives V=AXABXAB;
      *> a zero-length AFTER delimiter taken as "no occurrence" gives
      *> CZ=00.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2INS01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S   PIC X(12) VALUE "AABAXBAACABA" GLOBAL.
       01  T   PIC X(12).
       01  U   PIC X(12).
       01  V   PIC X(7) VALUE "ABABXAB".
       01  C1  PIC 99 VALUE 0.
       01  C2  PIC 99 VALUE 0.
       01  C3  PIC 99 VALUE 0.
       01  C4  PIC 99 VALUE 0.
       01  C5  PIC 99 VALUE 0.
       01  C6  PIC 99 VALUE 0.
       01  C7  PIC 99 VALUE 0.
       01  C8  PIC 99 VALUE 0.
       01  C9  PIC 99 VALUE 0.
       01  ZN  PIC 9 VALUE 0.
       01  ZG.
           05  ZE  PIC X OCCURS 0 TO 3 TIMES DEPENDING ON ZN.
       PROCEDURE DIVISION.
       MAIN.
           INSPECT S TALLYING C1 FOR ALL "A".
           INSPECT S TALLYING C2 FOR LEADING "A".
           INSPECT S TALLYING C3 FOR CHARACTERS BEFORE INITIAL "X".
           INSPECT S TALLYING C4 FOR ALL "AB" AFTER INITIAL "X".
           INSPECT S TALLYING C5 FOR ALL "AA" C6 FOR ALL "A".
           INSPECT S TALLYING C7 FOR ALL "A" AFTER INITIAL "Q".
           INSPECT S TALLYING C8 FOR ALL "A" BEFORE INITIAL "Q".
           INSPECT S TALLYING C9 FOR LEADING "A" AFTER INITIAL "B".
           MOVE S TO T.
           INSPECT T REPLACING FIRST "A" BY "Z" AFTER INITIAL "B".
           MOVE S TO U.
           INSPECT U REPLACING CHARACTERS BY "*"
               AFTER INITIAL "X" BEFORE INITIAL "C".
           INSPECT V REPLACING ALL "B" BY "X" BEFORE INITIAL "X".
           DISPLAY "C1=" C1 " C2=" C2 " C3=" C3 " C4=" C4.
           DISPLAY "C5=" C5 " C6=" C6 " C7=" C7 " C8=" C8 " C9=" C9.
           DISPLAY "T=" T.
           DISPLAY "U=" U.
           DISPLAY "V=" V.
           CALL "G2INS01Z" USING BY CONTENT ZG.
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2INS01Z.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CZ  PIC 99 VALUE 0.
       01  CY  PIC 99 VALUE 0.
       01  PL  PIC 9.
       LINKAGE SECTION.
       01  P   PIC X ANY LENGTH.
       PROCEDURE DIVISION USING P.
       MAIN.
           INSPECT S TALLYING CZ FOR ALL "A" AFTER INITIAL P.
           INSPECT S TALLYING CY FOR CHARACTERS BEFORE INITIAL P.
           MOVE FUNCTION LENGTH(P) TO PL.
           DISPLAY "Z CZ=" CZ " CY=" CY " L=" PL.
           EXIT PROGRAM.
       END PROGRAM G2INS01Z.
       END PROGRAM G2INS01.
      *>--- test
      *> id: g2ins41-sr3-cd-figurative-class
      *> rules: [2002-SR-14.8.21.2-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.21.2 SR3 - a figurative constant operand of INSPECT
      *> whose identifier-1 is a record item under a 2002 output CD (the
      *> record description entries after a CD are ordinary data
      *> description entries, §2002:A.1.1.2). The CD facility is
      *> obsolete at 2002 (COBOL0903 warning; the case is accepted).
      *> "If literal-1, literal-2, or literal-4 is a figurative
      *> constant, it refers to an implicit one character data item.
      *> When identifier-1 is of class national, the class of the
      *> figurative constant is national; when identifier-1 is of class
      *> boolean, the figurative constant is of class boolean and only
      *> the figurative constant ZERO may be specified; otherwise, the
      *> class of the figurative constant is alphanumeric."
      *> EXPECTED (each derived from that text):
      *>   1 NATIONAL SPACE OK  CN (PIC N(3), N"A B"): SPACE is a
      *>                        one-character national space, so
      *>                        REPLACING ALL SPACE BY N"Z" gives N"AZB"
      *>   2 BOOLEAN ZERO=02    CB (PIC 1(4), B"1010"): ZERO is the
      *>                        boolean B"0", one position, found twice
      *>   3 ALNUM SPACE=02     CX ("A  BC"): SPACE is one alphanumeric
      *>                        character, each of the two counted
      *>   4 BEFORE SPACE=01    literal-2 SPACE is one character: one
      *>                        character ("A") precedes the first space
      *>   5 CY=AB*C            literal-4 SPACE is one character, so
      *>                        CONVERTING SPACE TO "*" maps the one
      *>                        space of "AB C"
      *> Why each leg can fail: a CD record item refused as
      *> identifier-1, a figurative constant given the wrong class (no
      *> national or boolean match: 1 WRONG, 2=00) or a length other
      *> than one character (3, 4 and 5 change).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2INS41.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C1 PIC 99 VALUE 0.
       01 C2 PIC 99 VALUE 0.
       01 C3 PIC 99 VALUE 0.
       COMMUNICATION SECTION.
       CD CDOUT FOR OUTPUT.
       01 CR.
          05 CN PIC N(3) VALUE N"A B".
          05 CB PIC 1(4) VALUE B"1010".
          05 CX PIC X(5) VALUE "A  BC".
          05 CY PIC X(4) VALUE "AB C".
       PROCEDURE DIVISION.
       MAIN.
           INSPECT CN REPLACING ALL SPACE BY N"Z".
           IF CN = N"AZB"
               DISPLAY "1 NATIONAL SPACE OK"
           ELSE
               DISPLAY "1 NATIONAL SPACE WRONG"
           END-IF.
           INSPECT CB TALLYING C1 FOR ALL ZERO.
           DISPLAY "2 BOOLEAN ZERO=" C1.
           INSPECT CX TALLYING C2 FOR ALL SPACE.
           DISPLAY "3 ALNUM SPACE=" C2.
           INSPECT CX TALLYING C3 FOR CHARACTERS BEFORE INITIAL SPACE.
           DISPLAY "4 BEFORE SPACE=" C3.
           INSPECT CY CONVERTING SPACE TO "*".
           DISPLAY "5 CY=" CY.
           GOBACK.
       END PROGRAM G2INS41.
      *>--- test
      *> id: g2ins42-sr3-cd-boolean-space-refused
      *> rules: [2002-SR-14.8.21.2-3]
      *> portable: unverified
      *>---
      *> §2002:14.8.21.2 SR3 - "when identifier-1 is of class boolean,
      *> the figurative constant is of class boolean and only the
      *> figurative constant ZERO may be specified". CB is a boolean
      *> record item under a 2002 output CD, so SPACE at the INSPECT
      *> line is refused at 2002 (COBOL1757). The accepted ZERO form on
      *> the same CD item is g2ins41-sr3-cd-figurative-class line 2.
      *> Why it can fail: the compiler accepts SPACE for a boolean CD
      *> item or reports another code.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2INS42.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C1 PIC 99 VALUE 0.
       COMMUNICATION SECTION.
       CD CDOUT FOR OUTPUT.
       01 CR.
          05 CB PIC 1(4) VALUE B"1010".
       PROCEDURE DIVISION.
       MAIN.
           INSPECT CB TALLYING C1 FOR ALL SPACE.
           DISPLAY "C1=" C1.
           STOP RUN.
       END PROGRAM G2INS42.
      *>--- test
      *> id: g2ins43-sr3-cd-numeric-literal-refused
      *> rules: [2002-SR-14.8.21.2-3]
      *> portable: unverified
      *>---
      *> §2002:14.8.21.2 SR3 - "Each literal shall be an alphanumeric,
      *> boolean, or national literal". CX is an alphanumeric record
      *> item under a 2002 output CD and literal-1 at the INSPECT line
      *> is the numeric literal 5, so it is refused at 2002
      *> (COBOL1757).
      *> Why it can fail: the compiler accepts the literal for a CD
      *> item or reports another code.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2INS43.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C2 PIC 99 VALUE 0.
       COMMUNICATION SECTION.
       CD CDOUT FOR OUTPUT.
       01 CR.
          05 CX PIC X(5) VALUE "A  BC".
       PROCEDURE DIVISION.
       MAIN.
           INSPECT CX TALLYING C2 FOR ALL 5.
           DISPLAY "C2=" C2.
           STOP RUN.
       END PROGRAM G2INS43.
      *>--- test
      *> id: g2ins44-sr3-cd-all-figurative-refused
      *> rules: [2002-SR-14.8.21.2-3]
      *> portable: unverified
      *>---
      *> §2002:14.8.21.2 SR3 - "Literal-1, literal-2, literal-3,
      *> literal-4 shall not be a figurative constant that begins with
      *> the word ALL". CX is an alphanumeric record item under a 2002
      *> output CD and literal-1 at the INSPECT line is ALL SPACE, so
      *> it is refused at 2002 (COBOL1757).
      *> Why it can fail: the compiler accepts the literal for a CD
      *> item or reports another code.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2INS44.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C2 PIC 99 VALUE 0.
       COMMUNICATION SECTION.
       CD CDOUT FOR OUTPUT.
       01 CR.
          05 CX PIC X(5) VALUE "A  BC".
       PROCEDURE DIVISION.
       MAIN.
           INSPECT CX TALLYING C2 FOR ALL ALL SPACE.
           DISPLAY "C2=" C2.
           STOP RUN.
       END PROGRAM G2INS44.
      *>--- test
      *> id: pb5646-inspect-national-group-literal-2002
      *> rules: [2002-SR-14.8.21.2-4]
      *> portable: unverified
      *>---
      *> ISO 2002 14.8.21.2 SR4: "If any of identifier-1 ... references
      *> an elementary data item or literal of class boolean or national,
      *> then all shall reference a data item or literal of class boolean
      *> or national, respectively." NG is a national group, which 2002
      *> 13.16.27.3 GR2b treats "as though it were an elementary data
      *> item of usage national and class and category national", so the
      *> alphanumeric literal "A" mixes classes: COBOL2306 (kb/Work
      *> PB5646: the group never triggered the rule and it compiled).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5646A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NG GROUP-USAGE NATIONAL.
          05 NA PIC N(3).
          05 NB PIC N(3).
       01 C1 PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT NG TALLYING C1 FOR ALL "A".
           STOP RUN.
      *>--- test
      *> id: g2-inspect-tally-replace-transitive
      *> rules: [2002-SR-14.8.21.2-8, 2002-GR-14.8.21.3-6, 2002-GR-14.8.21.3-10, 2002-GR-14.8.21.3-15]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.21.2 SR8 (FORMAT 1) - "Identifier-1 is a sending
      *>   operand." So a sending-only identifier, a function-identifier
      *>   (§2002:8.4.2.2.2 SR1 "A function-identifier shall not be
      *>   specified as a receiving operand."), is a format 1
      *>   identifier-1: lines F1, F2, D4.
      *> §2002:14.8.21.3 GR6 - "each properly matched occurrence of
      *>   literal-1 is tallied (format 1) or replaced by literal-3
      *>   (format 2)": lines P1, P2, P3, D1, D2.
      *> §2002:14.8.21.3 GR10 - "The content of the data item referenced
      *>   by identifier-2 is not initialized by the execution of the
      *>   INSPECT statement.": lines F2, C1, C2, D1, D3.
      *> §2002:14.8.21.3 GR15 - "The ALL, FIRST, and LEADING phrases are
      *>   transitive across the operands that follow them until
      *>   another ALL, FIRST, or LEADING phrase is encountered.":
      *>   lines C2, T1, T2, T3, D3.
      *> The D lines put identifier-1, identifier-2, identifier-3 and
      *> identifier-5 in the record of a 2002 output CD (the
      *> communication facility is obsolete at 2002 and draws a
      *> warning; no INSPECT rule names a section). Every cite.py
      *> --check here is OK.
      *> DERIVATION.
      *>  F1 UPPER-CASE("abbcb") = "ABBCB": ALL "B" (GR11a) adds 3 to 0;
      *>     S itself is untouched (sending)          -> F1=03 [abbcb]
      *>  F2 same identifier-1, ALL "A", counter NOT reset: 3 + 1
      *>                                              -> F2=04
      *>  P1 "ABCABCAB" ALL "AB": matches at 1, 4, 7  -> P1=03
      *>  P2 same, REPLACING ALL "AB" BY "xy"         -> P2=[xyCxyCxy]
      *>  P3 "AAA" ALL "AA": match at 1-2, scan resumes at 3 (GR7c),
      *>     one character is left, no second match   -> P3=01
      *>  C1 counter preset 05, "AAB" ALL "A" adds 2  -> C1=07
      *>  C2 format 3 (GR18), counter preset 10, "ABABAB" TALLYING ALL
      *>     "B" adds 3; REPLACING FIRST "A" BY "Q" "B" BY "R": FIRST
      *>     carries to "B", so only the leftmost "A" and the leftmost
      *>     "B" change (GR16d)                       -> C2=13 [QRABAB]
      *>  T1 "ABAB" FIRST "A" BY "X" "B" BY "Y": "B" is FIRST too
      *>     (an ALL "B" would give XYAY)             -> T1=[XYAB]
      *>  T2 "ABCABC" FIRST "A" BY "X" ALL "B" BY "Y" "C" BY "Z": ALL
      *>     ends FIRST's reach, "C" takes ALL        -> T2=[XYZAYZ]
      *>  T3 "AABA" LEADING "A" BY "X" "B" BY "Y": "B" is LEADING too;
      *>     its occurrence at 3 is not at the point where comparison
      *>     began (GR16c), so it stays (ALL would give XXYA)
      *>                                              -> T3=[XXBA]
      *>  D1 CD record: R1="AABAAC", RN preset 01, ALL "A" adds 4
      *>                                              -> D1=05
      *>  D2 R1 REPLACING ALL RP ("AB") BY RQ ("xy"): "AA" at 1 does
      *>     not match, "AB" at 2-3 does, then "AA", "AC", "C" do not
      *>                                              -> D2=[AxyAAC]
      *>  D3 R1="ABABAB", RN preset 10, as C2         -> D3=13 [QRABAB]
      *>  D4 R1="aqbqcq", RN=0, INSPECT FUNCTION UPPER-CASE(R1)
      *>     TALLYING RN FOR ALL "Q"                  -> D4=03 [aqbqcq]
      *> A leg fails if a function-identifier is refused as format 1
      *> identifier-1 or is written to, if a match is missed or counted
      *> twice, if a counter is cleared, or if an adjective does not
      *> carry to the operands that follow it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2INS06.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S  PIC X(5) VALUE "abbcb".
       01  T  PIC 99 VALUE 0.
       01  N5 PIC 99 VALUE 5.
       01  N9 PIC 99 VALUE 10.
       01  X2 PIC X(8) VALUE "ABCABCAB".
       01  X3 PIC X(3) VALUE "AAA".
       01  X4 PIC X(3) VALUE "AAB".
       01  X5 PIC X(4).
       01  X6 PIC X(6).
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           TEXT LENGTH IS OTL.
       01  OUTREC.
           05 R1 PIC X(6).
           05 RN PIC 99.
           05 RP PIC X(2).
           05 RQ PIC X(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT FUNCTION UPPER-CASE(S) TALLYING T FOR ALL "B".
           DISPLAY "F1=" T " [" S "]".
           INSPECT FUNCTION UPPER-CASE(S) TALLYING T FOR ALL "A".
           DISPLAY "F2=" T.
           MOVE 0 TO T.
           INSPECT X2 TALLYING T FOR ALL "AB".
           DISPLAY "P1=" T.
           INSPECT X2 REPLACING ALL "AB" BY "xy".
           DISPLAY "P2=[" X2 "]".
           MOVE 0 TO T.
           INSPECT X3 TALLYING T FOR ALL "AA".
           DISPLAY "P3=" T.
           INSPECT X4 TALLYING N5 FOR ALL "A".
           DISPLAY "C1=" N5.
           MOVE "ABABAB" TO X6.
           INSPECT X6 TALLYING N9 FOR ALL "B"
                   REPLACING FIRST "A" BY "Q" "B" BY "R".
           DISPLAY "C2=" N9 " [" X6 "]".
           MOVE "ABAB" TO X5.
           INSPECT X5 REPLACING FIRST "A" BY "X" "B" BY "Y".
           DISPLAY "T1=[" X5 "]".
           MOVE "ABCABC" TO X6.
           INSPECT X6 REPLACING FIRST "A" BY "X"
                                ALL "B" BY "Y" "C" BY "Z".
           DISPLAY "T2=[" X6 "]".
           MOVE "AABA" TO X5.
           INSPECT X5 REPLACING LEADING "A" BY "X" "B" BY "Y".
           DISPLAY "T3=[" X5 "]".
           MOVE "AABAAC" TO R1.
           MOVE 1 TO RN.
           INSPECT R1 TALLYING RN FOR ALL "A".
           DISPLAY "D1=" RN.
           MOVE "AB" TO RP.
           MOVE "xy" TO RQ.
           INSPECT R1 REPLACING ALL RP BY RQ.
           DISPLAY "D2=[" R1 "]".
           MOVE "ABABAB" TO R1.
           MOVE 10 TO RN.
           INSPECT R1 TALLYING RN FOR ALL "B"
                   REPLACING FIRST "A" BY "Q" "B" BY "R".
           DISPLAY "D3=" RN " [" R1 "]".
           MOVE "aqbqcq" TO R1.
           MOVE 0 TO RN.
           INSPECT FUNCTION UPPER-CASE(R1) TALLYING RN FOR ALL "Q".
           DISPLAY "D4=" RN " [" R1 "]".
           GOBACK.
       END PROGRAM G2INS06.
