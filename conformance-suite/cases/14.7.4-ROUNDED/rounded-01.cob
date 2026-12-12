      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5575_standard_rounded_truncation_is_a_phrase
      *> rules: [GR-14.7.4.3-2]
      *> accept: [2014]
      *> main: yes
      *>---
      *> kb/Work PB5575 - under ARITHMETIC IS STANDARD (2014) the 31-digit
      *> rounding of a final transfer belongs only to a resultant "for which
      *> the ROUNDED phrase has not been specified" (§2014:8.8.1.3.1.3.4
      *> situation 3, and §2014:8.8.1.3.1.3.1 the same). ROUNDED MODE IS
      *> TRUNCATION is a ROUNDED phrase whose mode is truncation, and so is
      *> a bare ROUNDED under DEFAULT ROUNDED MODE IS TRUNCATION. The
      *> compiler read the mode alone and rounded both to 31 digits first.
      *> Hand derivation, K = 3: 1 / K * K is the 32-digit
      *> .99999999999999999999999999999999 (§2014:8.8.1.3.4, each product
      *> truncated to 32 digits).
      *>   T1 COMPUTE R ROUNDED MODE IS TRUNCATION: the phrase is written,
      *>      so no 31-digit rounding; truncated to PIC V9(5): .99999, and
      *>      no size error.
      *>   T2 the same without ROUNDED: rounded to 31 digits it is 1.000...,
      *>      which PIC V9(5) cannot hold: the size error condition.
      *>   T3 ADD CORRESPONDING G1 TO G2 ROUNDED MODE IS TRUNCATION, G1's F
      *>      .9999999999999999999999999999999 (31 digits) and G2's F
      *>      .000000000000000000000000000001 (PIC 9V9(30)): the sum
      *>      1.0000000000000000000000000000009 has 32 digits; truncated at
      *>      G2's 30 decimals it is 1.
      *>   T3N the same ADD without ROUNDED: the sum is rounded to 31 digits
      *>      first, 1.000000000000000000000000000001, which G2 holds.
      *>   T4 bare ROUNDED under DEFAULT ROUNDED MODE IS TRUNCATION: .99999.
      *> A leg fails if the written phrase is read by its mode: T1 and T4
      *> would then store .00000 with a size error, and T3 the T3N value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5575RT.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 3.
       01 R PIC V9(5).
       01 G1.
          05 F PIC V9(31) VALUE .9999999999999999999999999999999.
       01 G2.
          05 F PIC 9V9(30) VALUE .000000000000000000000000000001.
       01 G3.
          05 F PIC 9V9(30) VALUE .000000000000000000000000000001.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R ROUNDED MODE IS TRUNCATION = 1 / K * K
               ON SIZE ERROR DISPLAY "T1 BAD SIZE"
               NOT ON SIZE ERROR
                   IF R = .99999 DISPLAY "T1 OK" ELSE DISPLAY "T1 BAD"
                   END-IF
           END-COMPUTE
           COMPUTE R = 1 / K * K
               ON SIZE ERROR DISPLAY "T2 OK"
               NOT ON SIZE ERROR DISPLAY "T2 BAD"
           END-COMPUTE
           ADD CORRESPONDING G1 TO G2 ROUNDED MODE IS TRUNCATION
           IF F OF G2 = 1 DISPLAY "T3 OK" ELSE DISPLAY "T3 BAD" END-IF
           ADD CORRESPONDING G1 TO G3
           IF F OF G3 = 1.000000000000000000000000000001
               DISPLAY "T3N OK" ELSE DISPLAY "T3N BAD" END-IF
           CALL "PB5575RD"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5575RD.
       OPTIONS.
           ARITHMETIC IS STANDARD
           DEFAULT ROUNDED MODE IS TRUNCATION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 3.
       01 R PIC V9(5).
       PROCEDURE DIVISION.
       MAIN-D.
           COMPUTE R ROUNDED = 1 / K * K
               ON SIZE ERROR DISPLAY "T4 BAD SIZE"
               NOT ON SIZE ERROR
                   IF R = .99999 DISPLAY "T4 OK" ELSE DISPLAY "T4 BAD"
                   END-IF
           END-COMPUTE
           GOBACK.
       END PROGRAM PB5575RD.
       END PROGRAM PB5575RT.
      *>--- test
      *> id: pb1196_float_resultant_rounded_mode
      *> rules: [GR-14.7.4.3-2, GR-14.7.4.3-3, GR-14.7.4.3-4, GR-14.7.4.3-6, GR-14.7.4.3-7, GR-14.7.4.3-8, GR-14.7.4.3-9, GR-14.7.4.3-10, GR-14.7.5-8, GR-14.7.5-L3.5]
      *> accept: [2014]
      *> portable: unverified
      *> main: yes
      *>---
      *> kb/Work PB1196 + PB1147 - the ROUNDED phrase and the size error
      *> condition on a FLOATING-POINT resultant identifier.
      *> 14.7.4.3 rules 3-10 speak of "the resultant identifier" with no
      *> floating-point exemption, and 0.1 / 0.7 / 16777217 are not
      *> FLOAT-SHORT values, so each mode picks a binary32 neighbour:
      *>   r10 (implied, r2): "rounded to the nearest value nearer to
      *>       zero"; r8 TOWARD-GREATER "the nearest larger value";
      *>   r3 AWAY-FROM-ZERO; r4/r5/r6 the NEAREST-* tie rules;
      *>   r7 PROHIBITED: EC-SIZE-TRUNCATION, the size error condition,
      *>       "the content of the resultant identifier is unchanged".
      *> A bare ROUNDED is NEAREST-AWAY-FROM-ZERO (11.9.6.3 r2).
      *> 14.7.5 case 3: a value further from zero than the resultant
      *> permits is the size error condition (no-phrase rule 4 names
      *> EC-SIZE-TRUNCATION).
      *> Expected values from the binary32 grid (Python struct):
      *>   0.1: neighbours 0.0999999940395 / 0.100000001490 (above)
      *>   0.7: neighbours 0.699999988079 (nearer) / 0.700000047684
      *>   16777217 = 2**24+1: midpoint of 16777216 (even) / 16777218
      *>   16777219: midpoint of 16777218 / 16777220 (even)
      *> and the binary64 grid: 0.1's neighbours 0.0999999999999999916
      *> and 0.1000000000000000055 (above); 0.5 is exact.
      *> PB1147: an outermost quotient under PROHIBITED (1 / 30 into
      *> PIC 9V9) is 14.7.4.3 r7's EC-SIZE-TRUNCATION, not OVERFLOW.
      *> Unchecked (EC-SIZE off, no phrase) an inexact PROHIBITED store
      *> leaves F1 unchanged (5) and continues: 14.7.4.3 r7 keeps the
      *> resultant either way (kb/Work PB3990, CONFORMANCE.md DOC-A.1-70).
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1196FLTRND14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F1  USAGE FLOAT-SHORT VALUE 5.
       01 D1  USAGE FLOAT-LONG.
       01 D   PIC 9V9 VALUE 5.
       01 W   PIC -9.9(11).
       01 WD  PIC -9.9(17).
       01 WB  PIC -9(9).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE F1 = 0.1
           MOVE F1 TO W DISPLAY "F1 = 0.1          " W
           COMPUTE F1 ROUNDED MODE IS TOWARD-LESSER = 0.1
           MOVE F1 TO W DISPLAY "F1 TL 0.1         " W
           COMPUTE F1 ROUNDED MODE IS TOWARD-GREATER = 0.1
           MOVE F1 TO W DISPLAY "F1 TG 0.1         " W
           COMPUTE F1 ROUNDED MODE IS TOWARD-GREATER = 0.7
           MOVE F1 TO W DISPLAY "F1 TG 0.7         " W
           COMPUTE F1 ROUNDED MODE IS AWAY-FROM-ZERO = 0.7
           MOVE F1 TO W DISPLAY "F1 AFZ 0.7        " W
           COMPUTE F1 ROUNDED MODE IS NEAREST-EVEN = 0.7
           MOVE F1 TO W DISPLAY "F1 NE 0.7         " W
           COMPUTE F1 = -0.1
           MOVE F1 TO W DISPLAY "F1 = -0.1         " W
           COMPUTE F1 ROUNDED MODE IS TOWARD-LESSER = -0.1
           MOVE F1 TO W DISPLAY "F1 TL -0.1        " W
           COMPUTE F1 ROUNDED = 16777217
           MOVE F1 TO WB DISPLAY "F1 ROUNDED 2**24+1" WB
           COMPUTE F1 ROUNDED MODE IS NEAREST-TOWARD-ZERO = 16777217
           MOVE F1 TO WB DISPLAY "F1 NTZ 2**24+1    " WB
           COMPUTE F1 ROUNDED MODE IS NEAREST-EVEN = 16777217
           MOVE F1 TO WB DISPLAY "F1 NE 2**24+1     " WB
           COMPUTE F1 ROUNDED MODE IS NEAREST-EVEN = 16777219
           MOVE F1 TO WB DISPLAY "F1 NE 2**24+3     " WB
           COMPUTE F1 ROUNDED MODE IS NEAREST-TOWARD-ZERO = 16777219
           MOVE F1 TO WB DISPLAY "F1 NTZ 2**24+3    " WB
           MOVE 5 TO F1
           COMPUTE F1 ROUNDED MODE IS PROHIBITED = 16777217
               ON SIZE ERROR DISPLAY "F1 PROHIB INEXACT SIZE ERROR "
                   FUNCTION TRIM (FUNCTION EXCEPTION-STATUS)
               NOT ON SIZE ERROR DISPLAY "F1 PROHIB INEXACT NOT ON"
           END-COMPUTE
           MOVE F1 TO WB DISPLAY "F1 UNCHANGED      " WB
           COMPUTE F1 ROUNDED MODE IS PROHIBITED = 16777216
               ON SIZE ERROR DISPLAY "F1 PROHIB EXACT SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "F1 PROHIB EXACT NOT ON"
           END-COMPUTE
           MOVE 5 TO F1
           COMPUTE F1 = 1.0E39
               ON SIZE ERROR DISPLAY "F1 1E39 SIZE ERROR "
                   FUNCTION TRIM (FUNCTION EXCEPTION-STATUS)
               NOT ON SIZE ERROR DISPLAY "F1 1E39 NOT ON"
           END-COMPUTE
           MOVE F1 TO WB DISPLAY "F1 UNCHANGED      " WB
           COMPUTE D1 = 0.1
           MOVE D1 TO WD DISPLAY "D1 = 0.1          " WD
           COMPUTE D1 ROUNDED MODE IS TOWARD-GREATER = 0.1
           MOVE D1 TO WD DISPLAY "D1 TG 0.1         " WD
           COMPUTE D1 ROUNDED MODE IS PROHIBITED = 0.5
               ON SIZE ERROR DISPLAY "D1 PROHIB 0.5 SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "D1 PROHIB 0.5 NOT ON"
           END-COMPUTE
           COMPUTE D1 ROUNDED MODE IS PROHIBITED = 0.1
               ON SIZE ERROR DISPLAY "D1 PROHIB 0.1 SIZE ERROR "
                   FUNCTION TRIM (FUNCTION EXCEPTION-STATUS)
               NOT ON SIZE ERROR DISPLAY "D1 PROHIB 0.1 NOT ON"
           END-COMPUTE
           DIVIDE 1 BY 30 GIVING D ROUNDED MODE IS PROHIBITED
               ON SIZE ERROR DISPLAY "D DIVIDE 1/30 SIZE ERROR "
                   FUNCTION TRIM (FUNCTION EXCEPTION-STATUS)
           END-DIVIDE
           COMPUTE D ROUNDED MODE IS PROHIBITED = 1 / 30
               ON SIZE ERROR DISPLAY "D COMPUTE 1/30 SIZE ERROR "
                   FUNCTION TRIM (FUNCTION EXCEPTION-STATUS)
           END-COMPUTE
           DISPLAY "D UNCHANGED       " D
       >>TURN EC-SIZE CHECKING OFF
           COMPUTE F1 ROUNDED MODE IS PROHIBITED = 0.1
           MOVE F1 TO W DISPLAY "F1 UNCHECKED      " W
           STOP RUN.
      *>--- test
      *> id: pb3990_prohibited_unchecked_keeps_the_resultant
      *> rules: [GR-14.7.4.3-7, GR-14.7.5-L3.4, GR-14.9.12.4-6, DOC-A.1-70, GR-14.7.5-L3.5]
      *> accept: [2014, 2023]
      *> portable: unverified
      *>---
      *> PB3990 - ROUNDED MODE IS PROHIBITED in an arithmetic statement
      *> with NO SIZE ERROR phrase and EC-SIZE checking off.
      *>
      *> ISO 14.7.4.3 rule 7: "If the PROHIBITED phrase is specified,
      *> and the arithmetic value cannot be represented exactly in the
      *> resultant identifier, the EC-SIZE-TRUNCATION exception
      *> condition is set to exist, the size error condition exists,
      *> and the content of the resultant identifier is unchanged".
      *> The rule keeps the resultant whether or not checking is on;
      *> with checking off 14.6.13.1.3 item 8 leaves only whether and
      *> how execution continues to the implementor, and CONFORMANCE.md
      *> DOC-A.1-70 continues (GnuCOBOL 3.2's disposition too). A value
      *> that is exact but too big is 14.7.5 case 3 alone and takes the
      *> no-phrase low-order digits (14.7.5 no-phrase rule 4, item 8).
      *> ROUNDED MODE is the 2014 phrase; the version matrix owns the
      *> gate below it.
      *>
      *> EVERY EXPECTED VALUE IS COMPUTED FROM THE RULE. Each receiver
      *> holds 7 before its statement; V = 1.5, V2 = 1.25, F2 = 1.5.
      *> Inexact, so unchanged (7): 1.5 into PIC 99 DISPLAY, COMP,
      *> COMP-5, COMP-3 and Z9; F2 (a COMP-2 sender) into PIC 99;
      *> 10 / 3 as a DIVIDE GIVING and as a COMPUTE quotient; V * V =
      *> 2.25 (MULTIPLY GIVING); 7 + 1.5 = 8.5 (ADD TO); -2.5 into S99
      *> (+07); 150.5 (inexact AND too big); 1.25 into Z9.9; 0.1 into
      *> a COMP-1 (binary32 holds no 0.1); 1.25 into +9.9E+99.
      *> T5 T6: one statement, ROUNDED only on T6: T5 truncates to 01,
      *> T6 keeps 07 - processing goes on to the next receiver.
      *> Exact: 2.0 stores 02; 150 is exact but past PIC 99, low-order
      *> 50. DIVIDE 10 BY 4 GIVING R5 PROHIBITED REMAINDER R6: 2.5 is
      *> inexact, R5 keeps 07; the remainder is item 8's (DOC-A.1-70,
      *> kb/Work PB3975): 10 - 2 * 4 = 2.
      *> GnuCOBOL 3.2 prints the same lines except K5 (it keeps 07 for
      *> the exact 2.0) and FS (it stores 0.1 into the COMP-1): ISO
      *> decides both, as the values above. It has no floating-point
      *> numeric-edited item, so FE is ISO's alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3990R7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D5 PIC 99 VALUE 7.
       01 B5 PIC 99 COMP VALUE 7.
       01 C5 PIC 99 COMP-5 VALUE 7.
       01 P5 PIC 99 COMP-3 VALUE 7.
       01 E5 PIC Z9 VALUE " 7".
       01 Q5 PIC 99 VALUE 7.
       01 N5 PIC 99 VALUE 7.
       01 M5 PIC 99 VALUE 7.
       01 X5 PIC 99 VALUE 7.
       01 A5 PIC 99 VALUE 7.
       01 S5 PIC S99 VALUE 7.
       01 SE PIC +99.
       01 T5 PIC 99 VALUE 7.
       01 T6 PIC 99 VALUE 7.
       01 K5 PIC 99 VALUE 7.
       01 K6 PIC 99 VALUE 7.
       01 K7 PIC 99 VALUE 7.
       01 R5 PIC 99 VALUE 7.
       01 R6 PIC 9 VALUE 7.
       01 E6 PIC Z9.9 VALUE " 7.0".
       01 FS USAGE COMP-1 VALUE 7.
       01 FSD PIC 9V9.
       01 FE PIC +9.9E+99 VALUE "+7.0E+00".
       01 F2 USAGE COMP-2 VALUE 1.5.
       01 V PIC 9V9 VALUE 1.5.
       01 V2 PIC 9V99 VALUE 1.25.
       PROCEDURE DIVISION.
           COMPUTE D5 ROUNDED MODE IS PROHIBITED = V.
           COMPUTE B5 ROUNDED MODE IS PROHIBITED = V.
           COMPUTE C5 ROUNDED MODE IS PROHIBITED = V.
           COMPUTE P5 ROUNDED MODE IS PROHIBITED = V.
           COMPUTE E5 ROUNDED MODE IS PROHIBITED = V.
           COMPUTE Q5 ROUNDED MODE IS PROHIBITED = F2.
           DIVIDE 3 INTO 10 GIVING N5 ROUNDED MODE IS PROHIBITED.
           COMPUTE M5 ROUNDED MODE IS PROHIBITED = 10 / 3.
           MULTIPLY V BY V GIVING X5 ROUNDED MODE IS PROHIBITED.
           ADD 1.5 TO A5 ROUNDED MODE IS PROHIBITED.
           COMPUTE S5 ROUNDED MODE IS PROHIBITED = -2.5.
           COMPUTE T5 T6 ROUNDED MODE IS PROHIBITED = V.
           COMPUTE K5 ROUNDED MODE IS PROHIBITED = 2.0.
           COMPUTE K6 ROUNDED MODE IS PROHIBITED = 150.
           COMPUTE K7 ROUNDED MODE IS PROHIBITED = 150.5.
           DIVIDE 10 BY 4 GIVING R5 ROUNDED MODE IS PROHIBITED
               REMAINDER R6.
           COMPUTE E6 ROUNDED MODE IS PROHIBITED = V2.
           COMPUTE FS ROUNDED MODE IS PROHIBITED = 0.1.
           COMPUTE FE ROUNDED MODE IS PROHIBITED = 1.25.
           MOVE S5 TO SE.
           MOVE FS TO FSD.
           DISPLAY "D5=" D5 " B5=" B5 " C5=" C5 " P5=" P5 " E5=" E5.
           DISPLAY "Q5=" Q5 " N5=" N5 " M5=" M5 " X5=" X5 " A5=" A5.
           DISPLAY "S5=" SE " T5=" T5 " T6=" T6.
           DISPLAY "K5=" K5 " K6=" K6 " K7=" K7.
           DISPLAY "R5=" R5 " R6=" R6 " E6=" E6.
           DISPLAY "FS=" FSD " FE=" FE.
           GOBACK.
       END PROGRAM PB3990R7.
