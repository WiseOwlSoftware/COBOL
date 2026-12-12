      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VI_5_9_5-3
      *> rules: [1985-GR-VI.5.9.5-3]
      *> portable: unverified
      *>---
      *> §1985:VI.5.9.5 GR3 (THE PICTURE CLAUSE). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1935 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICTEST.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-EDIT PIC $$$ZZ9.
       PROCEDURE DIVISION.
       P1.
           MOVE 5 TO W-EDIT.
           DISPLAY W-EDIT.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-VI_5_9_5-4
      *> rules: [1985-GR-VI.5.9.5-4]
      *> accept: [85]
      *>---
      *> §1985:VI.5.9.5 GR4 (THE PICTURE CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIMPINS.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E-SPACE   PIC 99B99B99.
       01  E-SLANT   PIC 99/99/99.
       01  E-ZERO    PIC 9990.
       01  E-COMMA   PIC 9,999.
       01  E-LASTC   PIC 999,.
       PROCEDURE DIVISION.
       P1.
           MOVE 123456 TO E-SPACE.
           MOVE 251231 TO E-SLANT.
           MOVE 123 TO E-ZERO.
           MOVE 1234 TO E-COMMA.
           MOVE 123 TO E-LASTC.
           DISPLAY E-SPACE.
           DISPLAY E-SLANT.
           DISPLAY E-ZERO.
           DISPLAY E-COMMA.
           DISPLAY E-LASTC.
           EXIT PROGRAM.
       END PROGRAM SIMPINS.
      *>--- test
      *> id: 1985-GR-VI_5_9_5-5
      *> rules: [1985-GR-VI.5.9.5-5]
      *> accept: [85]
      *>---
      *> §1985:VI.5.9.5 GR5 (THE PICTURE CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EDTEST.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SRC PICTURE 9(3)V99 VALUE 12.34.
       01  ED  PICTURE 999.99.
       01  ED2 PICTURE 99..
       PROCEDURE DIVISION.
       P1.
           MOVE SRC TO ED.
           MOVE SRC TO ED2.
           DISPLAY ED.
           DISPLAY ED2.
           EXIT PROGRAM.
       END PROGRAM EDTEST.
      *>--- test
      *> id: g85_f08_02
      *> rules: [1985-GR-VI.5.9.5-5]
      *> accept: [85]
      *>---
      *> §1985:VI.5.9.5 GR5 - special insertion editing: "The '.'
      *> (period) is used as the insertion character. In addition to
      *> being an insertion character it also represents the decimal
      *> point for alignment purposes. The insertion character used for
      *> the actual decimal point is counted in the size of the item." A
      *> final '.' is followed by the separator period ("two consecutive
      *> periods"), and "the appearance of the insertion character in
      *> the item in the same position as shown in the
      *> character-string."
      *> Expected (derived):
      *>   E1 PIC 999.99 <- 12.34: aligned on the '.', "012.34"; G1
      *>     shows E1 then "|", so "012.34|" proves the '.' is counted
      *>     (6 chars).
      *>   E1 <- 5.6: "005.60".
      *>   E2 PIC 9.999 <- 12.34: one integer place, "2.340".
      *>   E3 PIC 99.. (final '.', then the separator) <- 12.34: "12.".
      *> A leg fails if the '.' is not counted (G1 shifts), if alignment
      *> is not on the '.', or if "99.." is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0802.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SRC                PIC 9(3)V99 VALUE 12.34.
       01  SRC2               PIC 9V9 VALUE 5.6.
       01  G1.
           05  E1             PIC 999.99.
           05  M1             PIC X VALUE "|".
       01  E2                 PIC 9.999.
       01  E3                 PIC 99..
       PROCEDURE DIVISION.
       P1.
           MOVE SRC TO E1.
           DISPLAY "G1=[" G1 "]".
           MOVE SRC2 TO E1.
           DISPLAY "E1=[" E1 "]".
           MOVE SRC TO E2.
           DISPLAY "E2=[" E2 "]".
           MOVE SRC TO E3.
           DISPLAY "E3=[" E3 "]".
           EXIT PROGRAM.
       END PROGRAM G85F0802.
      *>--- test
      *> id: g85_f08_03
      *> rules: [1985-GR-VI.5.9.5-5]
      *> accept: [85]
      *>---
      *> §1985:VI.5.9.5 GR5 - the DECIMAL-POINT IS COMMA leg: a final
      *> insertion character is followed by the separator period, giving
      *> "the combination of ',.' if the DECIMAL-POINT IS COMMA clause
      *> is used".  §1985:VI.4.5.4 GR12 exchanges the functions of comma
      *> and period in the PICTURE character-string and in numeric
      *> literals, so ',' is the special insertion character (actual
      *> decimal point).
      *> Expected (derived):
      *>   E1 PIC 9999,99 <- 1234,5: "1234,50"; G1 = E1 + "|" =
      *>     "1234,50|" (the ',' is counted: 7 characters).
      *>   E2 PIC 9.999,99 <- 1234,5: '.' is now simple insertion,
      *>     "1.234,50".
      *>   E3 PIC 9999, (',' last, then the separator: ",.") <- 1234,5:
      *>     "1234,".
      *> A leg fails if ',' is not the aligned decimal point, if it is
      *> not counted, or if the ",." spelling is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0803.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SRC                PIC 9(4)V99 VALUE 1234,5.
       01  G1.
           05  E1             PIC 9999,99.
           05  M1             PIC X VALUE "|".
       01  E2                 PIC 9.999,99.
       01  E3                 PIC 9999,.
       PROCEDURE DIVISION.
       P1.
           MOVE SRC TO E1.
           DISPLAY "G1=[" G1 "]".
           MOVE SRC TO E2.
           DISPLAY "E2=[" E2 "]".
           MOVE SRC TO E3.
           DISPLAY "E3=[" E3 "]".
           EXIT PROGRAM.
       END PROGRAM G85F0803.
      *>--- test
      *> id: 1985-GR-VI_5_9_5-6
      *> rules: [1985-GR-VI.5.9.5-6]
      *> accept: [85]
      *>---
      *> §1985:VI.5.9.5 GR6 (THE PICTURE CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FIXINS.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E1 PIC +999.
       01  E2 PIC -999.
       01  E3 PIC $999CR.
       01  E4 PIC $999DB.
       PROCEDURE DIVISION.
       P1.
           MOVE 12 TO E1.
           DISPLAY E1.
           MOVE -12 TO E1.
           DISPLAY E1.
           MOVE 5 TO E2.
           DISPLAY "[" E2 "]".
           MOVE -5 TO E2.
           DISPLAY "[" E2 "]".
           MOVE -7 TO E3.
           DISPLAY E3.
           MOVE 7 TO E3.
           DISPLAY "[" E3 "]".
           MOVE -7 TO E4.
           DISPLAY E4.
           EXIT PROGRAM.
       END PROGRAM FIXINS.
      *>--- test
      *> id: 1985-GR-VI_5_9_5-7
      *> rules: [1985-GR-VI.5.9.5-7]
      *> accept: [85]
      *>---
      *> §1985:VI.5.9.5 GR7 (THE PICTURE CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLT85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F-CUR   PIC $$$$.99.
       01  F-EMB   PIC $$,$$$.99.
       01  F-MIN   PIC ----.99.
       01  F-PLS   PIC ++,+++.++.
       01  F-ALL   PIC $$$$.$$.
       01  F-CM    PIC $$$$-.
       01  F-CP    PIC $$$$+.
       01  F-CCR   PIC $$$$CR.
       01  F-CDB   PIC $$$$DB.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 12.34 TO F-CUR.
           DISPLAY "A1[" F-CUR "]".
           MOVE .05 TO F-CUR.
           DISPLAY "A2[" F-CUR "]".
           MOVE 12345.67 TO F-CUR.
           DISPLAY "A3[" F-CUR "]".
           MOVE 1234 TO F-EMB.
           DISPLAY "B1[" F-EMB "]".
           MOVE 12 TO F-EMB.
           DISPLAY "B2[" F-EMB "]".
           MOVE -1.5 TO F-MIN.
           DISPLAY "C1[" F-MIN "]".
           MOVE 1.5 TO F-MIN.
           DISPLAY "C2[" F-MIN "]".
           MOVE -.05 TO F-MIN.
           DISPLAY "C3[" F-MIN "]".
           MOVE 1234.5 TO F-PLS.
           DISPLAY "D1[" F-PLS "]".
           MOVE 234.5 TO F-PLS.
           DISPLAY "D2[" F-PLS "]".
           MOVE -12.3 TO F-PLS.
           DISPLAY "D3[" F-PLS "]".
           MOVE .07 TO F-PLS.
           DISPLAY "D4[" F-PLS "]".
           MOVE ZERO TO F-PLS.
           DISPLAY "D5[" F-PLS "]".
           MOVE 1.5 TO F-ALL.
           DISPLAY "E1[" F-ALL "]".
           MOVE ZERO TO F-ALL.
           DISPLAY "E2[" F-ALL "]".
           MOVE -123 TO F-CM.
           DISPLAY "F1[" F-CM "]".
           MOVE 45 TO F-CM.
           DISPLAY "F2[" F-CM "]".
           MOVE ZERO TO F-CM.
           DISPLAY "F3[" F-CM "]".
           MOVE -5 TO F-CP.
           DISPLAY "G1[" F-CP "]".
           MOVE 5 TO F-CP.
           DISPLAY "G2[" F-CP "]".
           MOVE -67 TO F-CCR.
           DISPLAY "H1[" F-CCR "]".
           MOVE 67 TO F-CCR.
           DISPLAY "H2[" F-CCR "]".
           MOVE -8 TO F-CDB.
           DISPLAY "I1[" F-CDB "]".
           MOVE 8 TO F-CDB.
           DISPLAY "I2[" F-CDB "]".
           EXIT PROGRAM.
       END PROGRAM FLT85.
      *>--- test
      *> id: g85_f08_04
      *> rules: [1985-GR-VI.5.9.5-8]
      *> accept: [85]
      *>---
      *> §1985:VI.5.9.5 GR8 - zero suppression editing with 'Z' (space)
      *> and '*' (asterisk), each symbol counted in the size; simple
      *> insertion characters embedded in or immediately right of the
      *> string are part of it; suppression stops at the first nonzero
      *> digit or the decimal point; an all-suppression picture with a
      *> zero value is all spaces ('Z') or all '*' except the actual
      *> decimal point ('*').
      *> Expected (derived):
      *>   G1 = Z1 PIC ZZZ.99 + "|" <- 5.07: "  5.07|" (6 positions).
      *>   Z1 <- 0.07: "   .07" (stops at the decimal point).
      *>   A1 PIC ***.99 <- 5.07: "**5.07";  <- 0.07: "***.07".
      *>   Z2 PIC Z,ZZ9 <- 45: "   45" (the ',' is part of the string);
      *>     <- 1234: "1,234".
      *>   A2 PIC *,**9 <- 45: "***45".
      *>   Z3 PIC ZZ/99 <- 5: "   05" ('/' right of the string is part
      *>     of it);  A3 PIC **/99 <- 5: "***05".
      *>   Z4 PIC ZZZ.ZZ <- 5.07: "  5.07"; <- 0.07: "   .07"; <- 0: six
      *>     spaces.
      *>   A4 PIC **,***.** <- 0: "******.**"; <- 12.5: "****12.50".
      *> A leg fails on any wrong replacement character or position.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0804.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  Z1             PIC ZZZ.99.
           05  M1             PIC X VALUE "|".
       01  A1                 PIC ***.99.
       01  Z2                 PIC Z,ZZ9.
       01  A2                 PIC *,**9.
       01  Z3                 PIC ZZ/99.
       01  A3                 PIC **/99.
       01  Z4                 PIC ZZZ.ZZ.
       01  A4                 PIC **,***.**.
       PROCEDURE DIVISION.
       P1.
           MOVE 5.07 TO Z1.
           DISPLAY "G1=[" G1 "]".
           MOVE 0.07 TO Z1.
           DISPLAY "Z1=[" Z1 "]".
           MOVE 5.07 TO A1.
           DISPLAY "A1=[" A1 "]".
           MOVE 0.07 TO A1.
           DISPLAY "A1=[" A1 "]".
           MOVE 45 TO Z2.
           DISPLAY "Z2=[" Z2 "]".
           MOVE 1234 TO Z2.
           DISPLAY "Z2=[" Z2 "]".
           MOVE 45 TO A2.
           DISPLAY "A2=[" A2 "]".
           MOVE 5 TO Z3.
           DISPLAY "Z3=[" Z3 "]".
           MOVE 5 TO A3.
           DISPLAY "A3=[" A3 "]".
           MOVE 5.07 TO Z4.
           DISPLAY "Z4=[" Z4 "]".
           MOVE 0.07 TO Z4.
           DISPLAY "Z4=[" Z4 "]".
           MOVE 0 TO Z4.
           DISPLAY "Z4=[" Z4 "]".
           MOVE 0 TO A4.
           DISPLAY "A4=[" A4 "]".
           MOVE 12.5 TO A4.
           DISPLAY "A4=[" A4 "]".
           EXIT PROGRAM.
       END PROGRAM G85F0804.
      *>--- test
      *> id: g85_f07_04
      *> rules: [1985-SR-VI.5.9.3-1]
      *> accept: [85]
      *>---
      *> §1985:VI.5.9.3 SR1 - "A PICTURE clause can be specified only
      *> at the elementary item level." Every PICTURE below is on an
      *> elementary item (levels 05 and 10); the groups WS-G and WS-S
      *> carry none, so each group's size is the sum of its elementary
      *> items. The compiler must accept the program. Line 1 shows the
      *> group WS-G as its elementary items in order: "AB", 012
      *> (PIC 999 VALUE 12) and the subgroup "XY" 7; line 2 the
      *> subgroup alone; line 3 an elementary item after a MOVE. A
      *> compiler that refuses a PICTURE on an elementary item fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0704.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-G.
           05  WS-A    PIC XX   VALUE "AB".
           05  WS-N    PIC 999  VALUE 12.
           05  WS-S.
               10  WS-X  PIC XX VALUE "XY".
               10  WS-D  PIC 9  VALUE 7.
       01  WS-N-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "[" WS-G "]".
           DISPLAY "[" WS-S "]".
           MOVE 345 TO WS-N.
           MOVE WS-N TO WS-N-E
           DISPLAY "[" WS-N-E "]".
           EXIT PROGRAM.
       END PROGRAM G85F0704.
      *>--- test
      *> id: 1985-SR-VI_5_9_3-2
      *> rules: [1985-SR-VI.5.9.3-2]
      *> accept: [85]
      *>---
      *> §1985:VI.5.9.3 SR2 (THE PICTURE CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICCAT.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NUM-ITEM   PIC 9(3).
       01  ALPH-ITEM  PIC X(3).
       01  EDIT-ITEM  PIC ZZ9.
       01  NUM-ITEM-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 7 TO NUM-ITEM.
           MOVE "7" TO ALPH-ITEM.
           MOVE 7 TO EDIT-ITEM.
           MOVE NUM-ITEM TO NUM-ITEM-E
           DISPLAY "N=" NUM-ITEM-E "|".
           DISPLAY "A=" ALPH-ITEM "|".
           DISPLAY "E=" EDIT-ITEM "|".
           EXIT PROGRAM.
       END PROGRAM PICCAT.
      *>--- test
      *> id: 1985-SR-VI_5_9_3-3
      *> rules: [1985-SR-VI.5.9.3-3]
      *> accept: [85]
      *>---
      *> §1985:VI.5.9.3 SR3 (THE PICTURE CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICLOW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A PIC x(5) VALUE "HELLO".
       01  WS-N PIC s9v9 VALUE -1.5.
       01  WS-E PIC z9.9cr.
       01  WS-B PIC xbx.
       01  WS-Z PIC zz9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE WS-N TO WS-E.
           MOVE "AB" TO WS-B.
           MOVE 7 TO WS-Z.
           DISPLAY WS-A.
           DISPLAY WS-E.
           DISPLAY WS-B.
           DISPLAY WS-Z.
           EXIT PROGRAM.
       END PROGRAM PICLOW.
      *>--- test
      *> id: 1985-SR-VI_5_9_3-4
      *> rules: [1985-SR-VI.5.9.3-4]
      *> portable: unverified
      *>---
      *> §1985:VI.5.9.3 SR4 (THE PICTURE CLAUSE). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2146 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "OK".
           STOP RUN.
