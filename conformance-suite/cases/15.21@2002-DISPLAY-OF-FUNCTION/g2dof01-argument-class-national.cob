      *>--- conformance-case
      *> id: g2dof01-argument-class-national
      *> rules: [2002-AR-15.21.2-1, 2014-AR-15.23.2-1,
      *>    2014-GR-8.5.2-T3.5, 2014-GR-8.5.2-p1, 2002-GR-8.5.2-T3.5,
      *>    2002-GR-8.5.2-p2, 2014-GR-8.5.2-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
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
      *>   converted argument. The correspondence is the implementor's, so
      *>   each result is compared with the conversion of a national
      *>   literal of the same content (and the national function's with
      *>   the national function of the same characters), not shown.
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
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE N"XY" TO NE
           MOVE 12.5 TO NNE
           IF FUNCTION DISPLAY-OF(NN) = FUNCTION DISPLAY-OF(N"ABC")
               DISPLAY "NAT=OK"
           ELSE
               DISPLAY "NAT=BAD"
           END-IF
           IF FUNCTION DISPLAY-OF(NE) = FUNCTION DISPLAY-OF(N"X Y")
               DISPLAY "NAT-ED=OK"
           ELSE
               DISPLAY "NAT-ED=BAD"
           END-IF
           IF FUNCTION DISPLAY-OF(NNE) = FUNCTION DISPLAY-OF(N" 12.5")
               DISPLAY "NUM-ED=OK"
           ELSE
               DISPLAY "NUM-ED=BAD"
           END-IF
           IF FUNCTION DISPLAY-OF(NG) = FUNCTION DISPLAY-OF(N"GHI")
               DISPLAY "NAT-GRP=OK"
           ELSE
               DISPLAY "NAT-GRP=BAD"
           END-IF
           IF FUNCTION DISPLAY-OF(N"LIT")
                 = FUNCTION DISPLAY-OF(N"L" & N"IT")
               DISPLAY "NAT-LIT=OK"
           ELSE
               DISPLAY "NAT-LIT=BAD"
           END-IF
           IF FUNCTION NATIONAL-OF(
                 FUNCTION DISPLAY-OF(FUNCTION NATIONAL-OF("FN")))
                 = FUNCTION NATIONAL-OF("FN")
               DISPLAY "NAT-FN=OK"
           ELSE
               DISPLAY "NAT-FN=BAD"
           END-IF
           STOP RUN.
