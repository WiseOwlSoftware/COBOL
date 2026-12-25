*>--- conformance-case
*> id: pb1227_constant_byte_length
*> rules: [GR-13.10.4-3, GR-13.10.4-5, FMT-13.6.2, FMT-13.10.2,
*>    2002-FMT-13.5.1, 2014-FMT-13.2.1, 2014-GR-13.10.3-3,
*>    2014-GR-13.10.3-5, FMT-13.2.1, 2002-FMT-13.1.1, 2002-GR-13.9.3-5,
*>    2002-FMT-13.14.1, FMT-13.16.2, 2002-GR-13.9.3-3]
*> accept: {from: 2002}
*> requires: [A.3-16]
*> source-format: free
*>---
      *> kb/Work PB1227 - CONSTANT AS BYTE-LENGTH OF data-name-1 (§2002:13.9).
      *> §2002:13.9.3 GR5: "the class and category of constant-name-1 is numeric. Constant-name-1 is an integer.
      *> The value of constant-name-1 is determined as specified in the BYTE-LENGTH intrinsic function with the
      *> exception that when data-name-1 is a variable-length data item, the maximum size of the data item is
      *> used." The byte size of a DISPLAY, national or binary item is the implementor's (§2002:13.16.58.3 GR7,
      *> GR8, GR13), so the test never prints a constant's value: it compares each constant with FUNCTION
      *> BYTE-LENGTH of the same item, which GR5 makes equal on every implementation.
      *>   K1  W  PIC X(4)                                    K1 = BYTE-LENGTH(W)
      *>   K2  WN PIC N(3)                                    K2 = BYTE-LENGTH(WN)
      *>   K3  WB BINARY-LONG                                 K3 = BYTE-LENGTH(WB)
      *>   K4  G = X(2) + N(2)                                K4 = BYTE-LENGTH(G)
      *>   K5  T = TN PIC 9 + E PIC X(3) OCCURS 1 TO 4 DEPENDING ON TN: the MAXIMUM size (GR5's exception).
      *>       FUNCTION BYTE-LENGTH(T) takes the current size (§2002:15.12.3 RV2, a sending item), so with
      *>       TN = 4 it equals K5 and with TN = 1 it is less than K5.
      *>   BUF is PIC X(K2): K2 is an integer, so it may set a PICTURE repetition (§2002:13.9.2 SR2), and BUF
      *>       has K2 character positions: FUNCTION LENGTH(BUF) = K2.
      *> LOCAL-STORAGE (§2002:13.5.1: 77-level-description-entry, constant-entry, record-description-entry):
      *> a 77, a constant entry, a type declaration and a record of that type.
      *>   LK  BYTE-LENGTH OF L77, PIC X(5)                    LK = BYTE-LENGTH(L77)
      *>   LT  LR is TYPE LTYPE, whose LT is PIC X(LK2), LK2 = LK - 3: FUNCTION LENGTH(LT OF LR) = LK - 3
      *> Every line prints Y.
      *> The negative halves: negative/pb1227-constant-byte-length-any-length (SR10) and
      *> negative/pb1227-constant-length-any-length (SR10's data-name-2 half).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1227BYTELEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W  PIC X(4).
       01 WN PIC N(3).
       01 WB USAGE BINARY-LONG.
       01 G.
          05 G1 PIC X(2).
          05 G2 PIC N(2).
       01 T.
          05 TN PIC 9.
          05 E  PIC X(3) OCCURS 1 TO 4 DEPENDING ON TN.
       01 K1 CONSTANT AS BYTE-LENGTH OF W.
       01 K2 CONSTANT AS BYTE-LENGTH OF WN.
       01 K3 CONSTANT AS BYTE-LENGTH OF WB.
       01 K4 CONSTANT AS BYTE-LENGTH OF G.
       01 K5 CONSTANT AS BYTE-LENGTH OF T.
       01 BUF PIC X(K2).
       LOCAL-STORAGE SECTION.
       77 L77 PIC X(5).
       01 LK CONSTANT AS BYTE-LENGTH OF L77.
       01 LK2 CONSTANT AS LK - 3.
       01 LTYPE TYPEDEF.
          05 LT PIC X(LK2).
       01 LR TYPE LTYPE.
       PROCEDURE DIVISION.
           IF K1 = FUNCTION BYTE-LENGTH(W) DISPLAY "K1 Y" ELSE DISPLAY "K1 N" END-IF
           IF K2 = FUNCTION BYTE-LENGTH(WN) DISPLAY "K2 Y" ELSE DISPLAY "K2 N" END-IF
           IF K3 = FUNCTION BYTE-LENGTH(WB) DISPLAY "K3 Y" ELSE DISPLAY "K3 N" END-IF
           IF K4 = FUNCTION BYTE-LENGTH(G) DISPLAY "K4 Y" ELSE DISPLAY "K4 N" END-IF
           MOVE 4 TO TN
           IF K5 = FUNCTION BYTE-LENGTH(T) DISPLAY "K5-MAX Y" ELSE DISPLAY "K5-MAX N" END-IF
           MOVE 1 TO TN
           IF K5 > FUNCTION BYTE-LENGTH(T) DISPLAY "K5-CUR Y" ELSE DISPLAY "K5-CUR N" END-IF
           IF FUNCTION LENGTH(BUF) = K2 DISPLAY "BUF Y" ELSE DISPLAY "BUF N" END-IF
           IF LK = FUNCTION BYTE-LENGTH(L77) DISPLAY "LK Y" ELSE DISPLAY "LK N" END-IF
           IF FUNCTION LENGTH(LT OF LR) = LK - 3 DISPLAY "LT Y" ELSE DISPLAY "LT N" END-IF
           STOP RUN.
