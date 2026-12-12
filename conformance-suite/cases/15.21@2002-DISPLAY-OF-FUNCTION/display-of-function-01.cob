      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2dof01-argument-class-national
      *> rules: [2002-AR-15.21.2-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:15.21.2 AR1 - "Argument-1 shall be of class national." Each
      *>   argument-1 below is of class national by §2002:8.5.2 Table 3 and
      *>   §2002:8.5.2.7, so each is ACCEPTED and converted:
      *>   NAT     PIC N(3), national by its PICTURE (8.5.2.7 item 1);
      *>   NAT-ED  PIC NBN, category national-edited (8.5.2.8), class
      *>           national;
      *>   NUM-ED  PIC ZZ9.9 USAGE NATIONAL, numeric-edited of usage
      *>           national, class national ("Numeric-edited (if usage is
      *>           national)");
      *>   NAT-GRP a group with GROUP-USAGE NATIONAL (8.5.2.7 item 4);
      *>   NAT-LIT the national literal N"LIT";
      *>   NAT-FN  FUNCTION NATIONAL-OF("FN"), a national function (8.5.2.7
      *>           item 5).
      *> §2002:15.21.3 RV1 and RV4: each national character becomes its
      *>   alphanumeric correspondent, the returned value as long as the
      *>   converted argument. The correspondence is WiseOwl's documented
      *>   identity (docs/conformance/7/DOC-A.1-33.md), so N"ABC" gives
      *>   "ABC", "X Y" stays "X Y", " 12.5" stays " 12.5"; LEN-NUM-ED is 5.
      *> Not of class national, and refused beside this case (not the
      *>   closing witness): PIC 999 USAGE NATIONAL, class numeric in 2002
      *>   (§2002:8.5.2.9 GR1; kb/Work PB5625 reading B),
      *>   g2dof02-argument-numeric-national; and an alphanumeric literal,
      *>   g2dof03-argument-alphanumeric.
      *> A compiler that refused any form above fails to compile the case;
      *>   one that converted the wrong characters prints other text.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DOF01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NN              PIC N(3) VALUE N"ABC".
       01  NE              PIC NBN.
       01  NNE             PIC ZZ9.9 USAGE NATIONAL.
       01  NG              GROUP-USAGE NATIONAL.
           05  NG1         PIC N(2) VALUE N"GH".
           05  NG2         PIC N(1) VALUE N"I".
       01  R               PIC X(8).
       01  L               PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE N"XY" TO NE
           MOVE 12.5 TO NNE
           MOVE FUNCTION DISPLAY-OF(NN) TO R
           DISPLAY "NAT=[" R "]"
           MOVE FUNCTION DISPLAY-OF(NE) TO R
           DISPLAY "NAT-ED=[" R "]"
           MOVE FUNCTION DISPLAY-OF(NNE) TO R
           DISPLAY "NUM-ED=[" R "]"
           MOVE FUNCTION LENGTH(FUNCTION DISPLAY-OF(NNE)) TO L
           DISPLAY "LEN-NUM-ED=" L
           MOVE FUNCTION DISPLAY-OF(NG) TO R
           DISPLAY "NAT-GRP=[" R "]"
           MOVE FUNCTION DISPLAY-OF(N"LIT") TO R
           DISPLAY "NAT-LIT=[" R "]"
           MOVE FUNCTION DISPLAY-OF(FUNCTION NATIONAL-OF("FN")) TO R
           DISPLAY "NAT-FN=[" R "]"
           GOBACK.
       END PROGRAM G2DOF01.
      *>--- test
      *> id: g2dof02-argument-numeric-national
      *> rules: [2002-AR-15.21.2-1]
      *> portable: unverified
      *>---
      *> §2002:15.21.2 AR1 - "Argument-1 shall be of class national."
      *>   A, PIC 999 USAGE NATIONAL, is class numeric in 2002
      *>   (§2002:8.5.2.9 GR1, Table 3; kb/Work PB5625 reading B),
      *>   not class national,
      *>   so the reference at line 22 is refused. This refusal stands
      *>   beside the accepted case g2dof01-argument-class-national; it is
      *>   not the closing witness.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DOF02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A               PIC 999 USAGE NATIONAL VALUE 123.
       01  R               PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION DISPLAY-OF(A) TO R
           DISPLAY R
           STOP RUN.
      *>--- test
      *> id: g2dof03-argument-alphanumeric
      *> rules: [2002-AR-15.21.2-1]
      *> portable: unverified
      *>---
      *> §2002:15.21.2 AR1 - "Argument-1 shall be of class national."
      *>   the literal "ABC" is an alphanumeric literal, class alphanumeric,
      *>   so the reference at line 20 is refused. This refusal stands
      *>   beside the accepted case g2dof01-argument-class-national; it is
      *>   not the closing witness.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DOF03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A               PIC X.
       01  R               PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION DISPLAY-OF("ABC") TO R
           DISPLAY R
           STOP RUN.
      *>--- test
      *> id: g2-display-of-arg2-length-refused
      *> rules: [2002-AR-15.21.2-2]
      *> portable: unverified
      *>---
      *> §2002:15.21.2 AR2 - argument-2 "shall be one character position
      *> in length". X2 is two character positions, so
      *> DISPLAY-OF(NN, X2) is refused at 2002. The accepted forms are
      *> g2-display-of-substitution-argument.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DSO02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NN      PIC N(3) VALUE N"ABC".
       01  X2      PIC X(2) VALUE "??".
       01  R       PIC X(3).
       PROCEDURE DIVISION.
       P-MAIN.
           MOVE FUNCTION DISPLAY-OF(NN, X2) TO R
           STOP RUN.
      *>--- test
      *> id: g2-display-of-substitution-argument
      *> rules: [2002-AR-15.21.2-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:15.21.2 AR2 - "Argument-2 shall be of class alphabetic or
      *> alphanumeric and shall be one character position in length.
      *> Argument-2 specifies an alphanumeric substitution character"
      *> for national characters with no alphanumeric correspondent.
      *> Each permitted form is written: a PIC X item (class
      *> alphanumeric), a PIC A item (class alphabetic) and a
      *> one-character alphanumeric literal.
      *> §2002:15.21.3 RV1 leaves the correspondence to the implementor;
      *> WiseOwl documents it as the total identity, every national
      *> character having its alphanumeric correspondent
      *> (docs/conformance/7/DOC-A.1-33.md), so §2002:15.21.3 RV2's
      *> substitution never fires and each result is argument-1's
      *> characters, of length 3 (§2002:15.21.3 RV4):
      *>   SX  DISPLAY-OF(NN, SUBX)  -> [ABC]
      *>   SA  DISPLAY-OF(NN, SUBA)  -> [ABC]
      *>   SL  DISPLAY-OF(NN, "#")   -> [ABC]
      *>   LEN LENGTH(DISPLAY-OF(NN, "#")) -> 003
      *>   WX  NW holds a CJK character between A and B; it corresponds,
      *>       so position 2 is not the substitute "#" and the result
      *>       equals DISPLAY-OF(NW) without argument-2 -> KEPT, SAME
      *> A leg fails if a permitted argument-2 form is refused, if the
      *> substitute replaces a character that has a correspondent, or if
      *> argument-2 alters the length.
      *> The over-long argument-2 is refused by
      *> g2-display-of-arg2-length-refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DSO01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NN      PIC N(3) VALUE N"ABC".
       01  NW      PIC N(3) VALUE N"A世B".
       01  SUBA    PIC A VALUE "Q".
       01  SUBX    PIC X VALUE "?".
       01  R       PIC X(3).
       01  R2      PIC X(3).
       01  L       PIC 9(3).
       PROCEDURE DIVISION.
       P-MAIN.
           MOVE FUNCTION DISPLAY-OF(NN, SUBX) TO R
           DISPLAY "SX=[" R "]"
           MOVE FUNCTION DISPLAY-OF(NN, SUBA) TO R
           DISPLAY "SA=[" R "]"
           MOVE FUNCTION DISPLAY-OF(NN, "#") TO R
           DISPLAY "SL=[" R "]"
           MOVE FUNCTION LENGTH(FUNCTION DISPLAY-OF(NN, "#")) TO L
           DISPLAY "LEN=" L
           MOVE FUNCTION DISPLAY-OF(NW, "#") TO R
           IF R(1:1) = "A" AND R(3:1) = "B" AND R(2:1) NOT = "#"
               DISPLAY "WX=KEPT"
           ELSE
               DISPLAY "WX=SUBSTITUTED"
           END-IF
           MOVE FUNCTION DISPLAY-OF(NW) TO R2
           IF R = R2 DISPLAY "WXEQ=SAME" ELSE DISPLAY "WXEQ=DIFF"
           END-IF
           GOBACK.
       END PROGRAM G2DSO01.
