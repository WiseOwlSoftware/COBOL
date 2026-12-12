      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-concat-operand-forms
      *> rules: [2002-FMT-8.8.3.1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:8.8.3.1 - "{ literal-1 | concatenation-expression-1 }
      *> & literal-2": the left operand is a literal or a concatenation
      *> expression, the right a literal. §2002:13.9.2 SR2 -
      *> "Constant-name-1 may be used anywhere that a format specifies a
      *> literal of the class and category of constant-name-1", so a
      *> constant-name is a literal-1 or literal-2 operand, with the
      *> effect "as if literal-1 ... were written where constant-name-1
      *> is written" (§2002:13.9.3 GR1). The value is "the
      *> concatenation of the value of the literals" (§2002:8.8.3.3
      *> GR2) and the expression is "equivalent to a literal of the
      *> same class and value" (§2002:8.8.3.3 GR3).
      *> K = "KK", KB = B"10", KN = N"Q".
      *> C1 VALUE "AB" & "CD" & "EF" (chained, PIC X(8)): [ABCDEF  ].
      *> C2 "X" & K & "Y" (constant as literal-2, then the expression
      *>    as concatenation-expression-1): XKKY.
      *> C3 K & "Z" (constant as literal-1): KKZ.
      *> C4 B"01" & B"1" & KB (boolean, chained, constant last): 01110.
      *> C5 KN & N"AB" & N"C" (national, constant first) = N"QABC": T.
      *> C6 the expression as a relation operand: "AB" & K = "ABKK": T.
      *> A refused operand fails the compile; an operand dropped or
      *> reordered changes the printed value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CAT05.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K  CONSTANT AS "KK".
       01  KB CONSTANT AS B"10".
       01  KN CONSTANT AS N"Q".
       01  W  PIC X(8) VALUE "AB" & "CD" & "EF".
       01  WB PIC 1(5).
       01  WN PIC N(4).
       01  W4 PIC X(4) VALUE "ABKK".
       PROCEDURE DIVISION.
           DISPLAY "C1 [" W "]".
           DISPLAY "C2 " "X" & K & "Y".
           DISPLAY "C3 " K & "Z".
           MOVE B"01" & B"1" & KB TO WB.
           DISPLAY "C4 " WB.
           MOVE KN & N"AB" & N"C" TO WN.
           IF WN = N"QABC" DISPLAY "C5 T" ELSE DISPLAY "C5 F".
           IF "AB" & K = W4 DISPLAY "C6 T" ELSE DISPLAY "C6 F".
           GOBACK.
       END PROGRAM G2CAT05.
      *>--- test
      *> id: g2002_concat_class_figurative_pairs
      *> rules: [2002-GR-8.8.3.3-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:8.8.3.3 GR1 - the class of a concatenation is a) that of
      *> the other operand when one operand is a figurative constant, b)
      *> "when both of the operands are figurative constants, the class
      *> alphanumeric", or c) the class of the operands.
      *> VALUE legs: §2002:13.16.61.2 SR5 admits only national literals
      *> for a national item, so W-NQ and W-QN (N"X" & QUOTE, QUOTE &
      *> N"X") are accepted only as national (a) and W-NC (N"A" & N"B")
      *> as national (c); W-AC, W-AZ and the CD record fields F-FF
      *> (SPACE & QUOTE, b) and F-NC (c) are alphanumeric. Values per
      *> §2002:8.8.3.3 GR2.
      *> BYTE-LENGTH legs (§2002:15.12.3 RV1): a national character is
      *> one UTF-16 code unit of two bytes (NW=Y), so a two-character
      *> national result has the byte length of N"XY" and an
      *> alphanumeric one that of "XY": BA, BA2 (a) and BC (c) national;
      *> BB (b) and BC2 (c) alphanumeric.
      *> WHY EACH LEG CAN FAIL: a figurative keeping its own class
      *> refuses W-NQ/W-QN or answers ALN in BA/BA2; a figurative pair
      *> typed national answers NAT in BB; a wrong value shows in
      *> C1..B2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CAT02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-AC  PIC X(6)  VALUE "AB" & "CD".
       01 W-NC  PIC N(2)  VALUE N"A" & N"B".
       01 W-NQ  PIC N(2)  VALUE N"X" & QUOTE.
       01 W-QN  PIC N(2)  VALUE QUOTE & N"X".
       01 W-AZ  PIC X(2)  VALUE "Q" & ZERO.
       01 W-X6  PIC X(6).
       COMMUNICATION SECTION.
       CD CIN FOR INPUT.
       01 CREC.
          05 F-FF    PIC X(2)  VALUE SPACE & QUOTE.
          05 F-NC    PIC X(4)  VALUE "AB" & "C" & SPACE.
          05 FILLER  PIC X(81).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "C1=[" W-AC "]".
           DISPLAY "C2=[" W-NC "]".
           DISPLAY "A1=[" W-NQ "]".
           DISPLAY "A2=[" W-QN "]".
           DISPLAY "A3=[" W-AZ "]".
           DISPLAY "B1=[" F-FF "]".
           DISPLAY "C3=[" F-NC "]".
           MOVE SPACE & QUOTE TO W-X6.
           DISPLAY "B2=[" W-X6 "]".
           IF FUNCTION BYTE-LENGTH(N"XY") > FUNCTION BYTE-LENGTH("XY")
              DISPLAY "NW=Y"
           ELSE
              DISPLAY "NW=N"
           END-IF.
           IF FUNCTION BYTE-LENGTH(N"X" & QUOTE)
              = FUNCTION BYTE-LENGTH(N"XY")
              DISPLAY "BA=NAT"
           ELSE
              DISPLAY "BA=ALN"
           END-IF.
           IF FUNCTION BYTE-LENGTH(QUOTE & N"X")
              = FUNCTION BYTE-LENGTH(N"XY")
              DISPLAY "BA2=NAT"
           ELSE
              DISPLAY "BA2=ALN"
           END-IF.
           IF FUNCTION BYTE-LENGTH(SPACE & QUOTE)
              = FUNCTION BYTE-LENGTH("XY")
              DISPLAY "BB=ALN"
           ELSE
              DISPLAY "BB=NAT"
           END-IF.
           IF FUNCTION BYTE-LENGTH(N"A" & N"B")
              = FUNCTION BYTE-LENGTH(N"XY")
              DISPLAY "BC=NAT"
           ELSE
              DISPLAY "BC=ALN"
           END-IF.
           IF FUNCTION BYTE-LENGTH("A" & "B")
              = FUNCTION BYTE-LENGTH("XY")
              DISPLAY "BC2=ALN"
           ELSE
              DISPLAY "BC2=NAT"
           END-IF.
           GOBACK.
       END PROGRAM G2CAT02.
      *>--- test
      *> id: g2_concat_cd_value
      *> rules: [2002-GR-8.8.3.3-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:8.8.3.3 GR3 - "A concatenation expression shall be
      *> equivalent to a literal of the same class and value, and may
      *> be used anywhere a literal of that class may be used."
      *> At 2002 one such place is the VALUE clause of a record under a
      *> CD in the communication section: §2002:13.16.61.3 GR4 has
      *> "VALUE clauses in the working-storage, local-storage, and
      *> communication sections take effect" in the initial state, and
      *> §2002:A.1.2.2 SR5 lets the first redefinition of an input CD's
      *> 87-position record hold VALUE clauses. 2023 has no CD, so this
      *> position is 2002's alone. The facility is obsolete at 2002
      *> (COBOL0903 warning), which does not fail the case.
      *> cite.py --check: OK §2002:8.8.3.3 GR2, GR3;
      *>   OK §2002:13.16.61.3 GR4, GR7; OK §2002:A.1.2.2 SR5.
      *> Expected, from the rules (GR2: the value is the operands'
      *> values joined; GR7: an alphanumeric literal is aligned left
      *> and space-filled, 14.5.8):
      *>   CDQ  PIC X(12) VALUE "QU" & "EUE1"  -> [QUEUE1      ]
      *>   CDS  PIC X(12) VALUE "S-" & "Q2" & "X" -> [S-Q2X       ]
      *>   CDQ = "QUEUE1" (the equivalent plain literal)     -> EQ=T
      *>   88 CDQ-ONE VALUE "QUE" & "UE1" (a level-88 VALUE literal
      *>   position under the CD record)                    -> 88=T
      *>   MOVE "AB" & "C" TO CDS (a procedure literal position over a
      *>   CD record item)                       -> [ABC         ]
      *> A fold that dropped or misplaced an operand, or a CD record
      *> whose VALUE did not take effect, changes a bracketed line; a
      *> concatenation refused in the CD position fails the compile.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CAT01.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD G2CDIN FOR INPUT.
       01  G2CDREC.
           05  CDQ                 PIC X(12) VALUE "QU" & "EUE1".
               88  CDQ-ONE         VALUE "QUE" & "UE1".
           05  CDS                 PIC X(12) VALUE "S-" & "Q2" & "X".
           05  FILLER              PIC X(63).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "CDQ=[" CDQ "]".
           DISPLAY "CDS=[" CDS "]".
           IF CDQ = "QUEUE1" DISPLAY "EQ=T" ELSE DISPLAY "EQ=F".
           IF CDQ-ONE DISPLAY "88=T" ELSE DISPLAY "88=F".
           MOVE "AB" & "C" TO CDS.
           DISPLAY "MOV=[" CDS "]".
           GOBACK.
       END PROGRAM G2CAT01.
      *>--- test
      *> id: g2-concat-boolean-161
      *> rules: [2002-SR-8.8.3.2-3]
      *> portable: unverified
      *>---
      *> §2002:8.8.3.2 SR3 - "For operands of class boolean, the length
      *> of the value resulting from concatenation shall be less than or
      *> equal to 160 boolean character positions." Four 40-position
      *> literals and a one-position literal make 161 positions, one
      *> more than the bound, so the entry is refused at 2002 (the
      *> 160-position value is accepted by g2-concat-160-bound).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CAT03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC 1(170) VALUE
           B"1111111111111111111111111111111111111111"
           & B"1111111111111111111111111111111111111111"
           & B"1111111111111111111111111111111111111111"
           & B"0000000000000000000000000000000000000001"
           & B"1".
       PROCEDURE DIVISION.
           STOP RUN.
      *>--- test
      *> id: g2-concat-160-bound
      *> rules: [2002-SR-8.8.3.2-3, 2002-SR-8.8.3.2-4]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:8.8.3.2 SR3 - "For operands of class boolean, the length
      *> of the value resulting from concatenation shall be less than or
      *> equal to 160 boolean character positions." §2002:8.8.3.2 SR4 -
      *> the same bound, "160 national character positions", for class
      *> national. A result of exactly 160 positions is therefore legal
      *> at 2002 (the 161-position siblings g2-concat-boolean-161 and
      *> g2-concat-national-161 are refused). Each value is four
      *> 40-position literals (§2002:8.8.3.3 GR2: the concatenation of
      *> the values):
      *> boolean 120 ones, 39 zeros, a one; national 120 A, 39 B, one C.
      *> Each is the VALUE of a 161-position item, so position 161 is
      *> the padding (boolean zero, national space) and position 160 is
      *> the last literal's last character.
      *> B1 XB(1:1)=1, XB(121:1)=0, XB(160:1)=1, XB(161:1)=0: T.
      *> N1 XN(1:1)=A, XN(121:1)=B, XN(160:1)=C, XN(161:1)=space: T.
      *> A refused 160 result fails the compile; a truncated or shifted
      *> value fails a position test.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CAT06.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  XB PIC 1(161) VALUE
           B"1111111111111111111111111111111111111111"
           & B"1111111111111111111111111111111111111111"
           & B"1111111111111111111111111111111111111111"
           & B"0000000000000000000000000000000000000001".
       01  XN PIC N(161) VALUE
           N"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"
           & N"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"
           & N"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"
           & N"BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC".
       PROCEDURE DIVISION.
           IF XB(1:1) = B"1" AND XB(121:1) = B"0"
              AND XB(160:1) = B"1" AND XB(161:1) = B"0"
               DISPLAY "B1 T" ELSE DISPLAY "B1 F".
           IF XN(1:1) = N"A" AND XN(121:1) = N"B"
              AND XN(160:1) = N"C" AND XN(161:1) = N" "
               DISPLAY "N1 T" ELSE DISPLAY "N1 F".
           GOBACK.
       END PROGRAM G2CAT06.
      *>--- test
      *> id: g2-concat-national-161
      *> rules: [2002-SR-8.8.3.2-4]
      *> portable: unverified
      *>---
      *> §2002:8.8.3.2 SR4 - "For operands of class national, the length
      *> of the value resulting from concatenation shall be less than or
      *> equal to 160 national character positions." Four 40-position
      *> literals and a one-position literal make 161 positions, one
      *> more than the bound, so the entry is refused at 2002 (the
      *> 160-position value is accepted by g2-concat-160-bound).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CAT04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC N(170) VALUE
           N"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"
           & N"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"
           & N"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"
           & N"BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC"
           & N"D".
       PROCEDURE DIVISION.
           STOP RUN.
