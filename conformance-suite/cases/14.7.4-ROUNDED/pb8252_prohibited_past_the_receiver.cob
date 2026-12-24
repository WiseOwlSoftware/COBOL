      *>--- conformance-case
      *> id: pb8252_prohibited_past_the_receiver
      *> rules: [GR-14.7.4.3-7, 2014-GR-14.7.3.2-7, DOC-A.1-70]
      *> accept: {from: 2014}
      *> requires: [A.3-14, A.3-22]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> PB8252 - ROUNDED MODE IS PROHIBITED and a value that is exact
      *> but too far from zero for the resultant identifier.
      *>
      *> ISO 14.7.4.3 rule 7 (14.7.3.2 rule 7 of 2014): "If the
      *> PROHIBITED phrase is specified, and the arithmetic value cannot
      *> be represented exactly in the resultant identifier, the
      *> EC-SIZE-TRUNCATION exception condition is set to exist, the
      *> size error condition exists, and the content of the resultant
      *> identifier is unchanged". 12345 has no representation in PIC
      *> 9(3), so the item keeps its content, whether or not checking is
      *> enabled. With checking off 14.6.13.1.3 leaves to the
      *> implementor only whether execution continues, and DOC-A.1-70
      *> continues.
      *>
      *> Every item holds 7 (700 for the P item, .007 for the VP item)
      *> before its statement. Each line shows the receiver after three
      *> statements:
      *>   the value that is too far, PROHIBITED: unchanged
      *>   a value the item holds, PROHIBITED: that value (the control)
      *>   the value that is too far, truncated: the low-order digits
      *>     (DOC-A.1-70, the control: only PROHIBITED keeps)
      *> The COMP-5 and floating-point items have no low-order digits of
      *> a decimal value, so their third column is left out.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8252R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W   PIC 9(5) VALUE 12345.
       01 WS  PIC S9(5) VALUE -12345.
       01 WB  PIC 9(9) VALUE 300000345.
       01 WP  PIC 9(9) VALUE 123456700.
       01 WR  PIC 9V9(5) VALUE 2.04321.
       01 F   USAGE FLOAT-LONG VALUE 1.0E+200.
       01 D   PIC 9(3).
       01 S   PIC S9(3).
       01 SX  PIC -(3)9.
       01 P   PIC 9(3) COMP-3.
       01 B   PIC 9(3) COMP.
       01 C   PIC 9(3) COMP-5.
       01 CX  PIC 9(6).
       01 N   PIC 9(3) USAGE NATIONAL.
       01 E   PIC ZZ9.9.
       01 EC1 PIC ZZ9 USAGE NATIONAL.
       01 L   PIC 9(3)P(2).
       01 LX  PIC 9(5).
       01 R   PIC VP9(4).
       01 RX  PIC 9.9(5).
       01 FS  USAGE FLOAT-SHORT.
       01 FE  PIC +9.99E+99.
       01 Q1  PIC X(9).
       01 Q2  PIC X(9).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 7 TO D.
           COMPUTE D ROUNDED MODE IS PROHIBITED = W.
           MOVE D TO Q1.
           COMPUTE D ROUNDED MODE IS PROHIBITED = W - 12000.
           MOVE D TO Q2.
           COMPUTE D = W + 1.
           DISPLAY "DISPLAY  " Q1 (1:3) " " Q2 (1:3) " " D.
           MOVE -7 TO S.
           COMPUTE S ROUNDED MODE IS PROHIBITED = WS.
           MOVE S TO SX MOVE SX TO Q1.
           COMPUTE S ROUNDED MODE IS PROHIBITED = WS + 12000.
           MOVE S TO SX MOVE SX TO Q2.
           COMPUTE S = WS - 1.
           MOVE S TO SX.
           DISPLAY "SIGNED   " Q1 (1:4) " " Q2 (1:4) " " SX.
           MOVE 7 TO P.
           COMPUTE P ROUNDED MODE IS PROHIBITED = W.
           MOVE P TO D MOVE D TO Q1.
           COMPUTE P ROUNDED MODE IS PROHIBITED = W - 12000.
           MOVE P TO D MOVE D TO Q2.
           COMPUTE P = W + 1.
           MOVE P TO D.
           DISPLAY "PACKED   " Q1 (1:3) " " Q2 (1:3) " " D.
           MOVE 7 TO B.
           COMPUTE B ROUNDED MODE IS PROHIBITED = W.
           MOVE B TO D MOVE D TO Q1.
           COMPUTE B ROUNDED MODE IS PROHIBITED = W - 12000.
           MOVE B TO D MOVE D TO Q2.
           COMPUTE B = W + 1.
           MOVE B TO D.
           DISPLAY "BINARY   " Q1 (1:3) " " Q2 (1:3) " " D.
           MOVE 7 TO C.
           COMPUTE C ROUNDED MODE IS PROHIBITED = WB.
           MOVE C TO CX MOVE CX TO Q1.
           COMPUTE C ROUNDED MODE IS PROHIBITED = WB - 300000000.
           MOVE C TO CX MOVE CX TO Q2.
           DISPLAY "COMP-5   " Q1 (1:6) " " Q2 (1:6).
           MOVE 7 TO N.
           COMPUTE N ROUNDED MODE IS PROHIBITED = W.
           MOVE N TO D MOVE D TO Q1.
           COMPUTE N ROUNDED MODE IS PROHIBITED = W - 12000.
           MOVE N TO D MOVE D TO Q2.
           COMPUTE N = W + 1.
           DISPLAY "NATIONAL " Q1 (1:3) " " Q2 (1:3) " " N.
           MOVE 7 TO E.
           COMPUTE E ROUNDED MODE IS PROHIBITED = W.
           MOVE E TO Q1.
           COMPUTE E ROUNDED MODE IS PROHIBITED = W - 12000.
           MOVE E TO Q2.
           COMPUTE E = W + 1.
           DISPLAY "EDITED   " Q1 (1:5) " " Q2 (1:5) " " E.
           MOVE 7 TO EC1.
           COMPUTE EC1 ROUNDED MODE IS PROHIBITED = W.
           DISPLAY "ED NAT   " EC1 WITH NO ADVANCING.
           COMPUTE EC1 ROUNDED MODE IS PROHIBITED = W - 12000.
           DISPLAY " " EC1 WITH NO ADVANCING.
           COMPUTE EC1 = W + 1.
           DISPLAY " " EC1.
           MOVE 700 TO L.
           COMPUTE L ROUNDED MODE IS PROHIBITED = WP.
           MOVE L TO LX MOVE LX TO Q1.
           COMPUTE L ROUNDED MODE IS PROHIBITED = WP - 123400000.
           MOVE L TO LX MOVE LX TO Q2.
           COMPUTE L = WP + 100.
           MOVE L TO LX.
           DISPLAY "P RIGHT  " Q1 (1:5) " " Q2 (1:5) " " LX.
           MOVE .007 TO R.
           COMPUTE R ROUNDED MODE IS PROHIBITED = WR.
           MOVE R TO RX MOVE RX TO Q1.
           COMPUTE R ROUNDED MODE IS PROHIBITED = WR - 2.
           MOVE R TO RX MOVE RX TO Q2.
           COMPUTE R = WR + .00001.
           MOVE R TO RX.
           DISPLAY "P LEFT   " Q1 (1:7) " " Q2 (1:7) " " RX.
           MOVE 7 TO FS.
           COMPUTE FS ROUNDED MODE IS PROHIBITED = F.
           MOVE FS TO D MOVE D TO Q1.
           COMPUTE FS ROUNDED MODE IS PROHIBITED = W - 12000.
           MOVE FS TO D MOVE D TO Q2.
           DISPLAY "FLOAT    " Q1 (1:3) " " Q2 (1:3).
           MOVE 7 TO FE.
           COMPUTE FE ROUNDED MODE IS PROHIBITED = F.
           MOVE FE TO Q1.
           COMPUTE FE ROUNDED MODE IS PROHIBITED = W - 12000.
           DISPLAY "FLOAT ED " Q1 " " FE.
           MOVE 7 TO D.
           COMPUTE D ROUNDED MODE IS PROHIBITED = F.
           DISPLAY "FROM FLT " D.
           STOP RUN.
       END PROGRAM PB8252R.
