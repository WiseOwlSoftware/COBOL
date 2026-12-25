*>--- conformance-case
*> id: convert_formats_types_and_digits
*> rules: [FMT-15.19.2, RV-15.19.1-T1.2, RV-15.19.1-T1.4,
*>    RV-15.19.1-T1.5, RV-15.6-T21.13, AR-15.19.3-4, AR-15.19.3-5,
*>    AR-15.19.3-7, RV-15.19.4-2, RV-15.19.4-4, RV-15.19.4-5, AR-15.19.3-2, AR-15.19.3-8,
*>    RV-15.19.4-3]
*> accept: {from: 2023}
*> requires: [A.3-15, A.3-23]
*> source-format: free
*>---
*> The codes of characters, the size of a national character and the
*> form of a binary item are the implementor's, so each value is
*> compared with another that has the same bits. X"4142" is two
*> characters whose bits the literal gives in hexadecimal.
*> Each source-format (ANY, ANUM, ALPHANUMERIC, HEX, NAT, NATIONAL) and
*> each destination-format (ANUM, NAT, both with HEX, BYTE) stands in
*> the program. NATIONAL-OF and DISPLAY-OF take alphanumeric and
*> national arguments only, which shows the types of the table in
*> §2023:15.19.1.
*> §2023:15.19.4 RV2, RV4: the bits 110 are filled with zero bits to
*> one character, alphanumeric or national: the digit C and as many
*> zeros as make up the digits of one character. RV5: HEX to BYTE gives
*> the bytes of the digits, X"00FF".
*> §2023:15.19.3 AR4: the digits stand in a display or a national
*> string. AR5: a numeric item of usage display is a string of
*> characters. AR7: ANY takes an item of any usage as it stands in
*> storage, so a binary, a packed-decimal and a national item give the
*> digits of the group that holds nothing else, and a numeric item that
*> holds spaces those of spaces.
*> Fails if the fill goes before the bits (0C, 06), if digits come from
*> the value of a number instead of its storage, or if a destination
*> has the other type.
IDENTIFICATION DIVISION.
PROGRAM-ID. CNVFORMS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 AN PIC X(2) VALUE X"4142".
01 AL PIC A(2) VALUE "AB".
01 NA PIC N(2) VALUE N"AB".
01 ND PIC N(4) VALUE N"4142".
01 X1 PIC X VALUE "A".
01 NA1 PIC N VALUE N"A".
01 BT PIC 1(3) USAGE BIT VALUE B"110".
01 D3 PIC 9(3) VALUE 5.
01 GB.
  05 BI PIC S9(4) USAGE BINARY VALUE -258.
01 GP.
  05 PK PIC S9(5) USAGE PACKED-DECIMAL VALUE 258.
01 GN.
  05 NN PIC N(2) VALUE N"AB".
01 GD.
  05 BAD PIC 9(3).
01 H PIC X(40).
01 H2 PIC X(40).
01 L PIC 9(3).
01 L1 PIC 9(3).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION DISPLAY-OF(FUNCTION NATIONAL-OF(
        FUNCTION CONVERT(AN ANUM ANUM HEX))) TO H
    DISPLAY "ANUM TO ANUM HEX      " H (1:6)
    MOVE FUNCTION CONVERT(AN ANY ALPHANUMERIC HEX) TO H
    DISPLAY "ANY TO ANUM HEX       " H (1:6)
    IF FUNCTION CONVERT("4142" HEX ALPHANUMERIC) = AN
        DISPLAY "HEX TO ANUM           OK"
    ELSE DISPLAY "HEX TO ANUM           WRONG" END-IF
    IF FUNCTION CONVERT(ND HEX ANUM) = AN
        DISPLAY "NATIONAL HEX TO ANUM  OK"
    ELSE DISPLAY "NATIONAL HEX TO ANUM  WRONG" END-IF
    IF FUNCTION NATIONAL-OF(FUNCTION CONVERT("4142" HEX BYTE))
            = FUNCTION NATIONAL-OF(AN)
        DISPLAY "HEX TO BYTE           OK"
    ELSE DISPLAY "HEX TO BYTE           WRONG" END-IF
    IF FUNCTION CONVERT("00FF" HEX BYTE) = X"00FF"
            AND FUNCTION LENGTH(FUNCTION CONVERT("00FF" HEX BYTE)) = 2
        DISPLAY "HEX TO BYTE           OK"
    ELSE DISPLAY "HEX TO BYTE           WRONG" END-IF
    IF FUNCTION CONVERT(AL ALPHANUMERIC NAT) = NA
        DISPLAY "ALPHABETIC TO NAT     OK"
    ELSE DISPLAY "ALPHABETIC TO NAT     WRONG" END-IF
    IF FUNCTION CONVERT(NA NAT ANUM) = AL
        DISPLAY "NAT TO ANUM           OK"
    ELSE DISPLAY "NAT TO ANUM           WRONG" END-IF
    MOVE FUNCTION CONVERT(NA NATIONAL ANUM HEX) TO H
    IF FUNCTION CONVERT(H (1:FUNCTION LENGTH(
            FUNCTION CONVERT(NA NAT ANUM HEX))) HEX NATIONAL) = NA
        DISPLAY "NAT TO HEX AND BACK   OK"
    ELSE DISPLAY "NAT TO HEX AND BACK   WRONG" END-IF
    MOVE FUNCTION DISPLAY-OF(
        FUNCTION CONVERT(NA NATIONAL NATIONAL HEX)) TO H2
    IF H2 = H
        DISPLAY "NAT TO NAT HEX        OK"
    ELSE DISPLAY "NAT TO NAT HEX        WRONG" END-IF
    IF FUNCTION CONVERT(D3 ANUM ANUM HEX)
            = FUNCTION CONVERT("005" ANUM ANUM HEX)
        DISPLAY "NUMERIC AS CHARACTERS OK"
    ELSE DISPLAY "NUMERIC AS CHARACTERS WRONG" END-IF
*> The fill
    MOVE FUNCTION CONVERT(BT ANY ANUM HEX) TO H
    MOVE FUNCTION LENGTH(FUNCTION CONVERT(BT ANY ANUM HEX)) TO L
    MOVE FUNCTION LENGTH(FUNCTION CONVERT(X1 ANY ANUM HEX)) TO L1
    IF H (1:1) = "C" AND H (2:L - 1) = ALL "0" AND L = L1
        DISPLAY "BITS TO ANUM HEX      OK"
    ELSE DISPLAY "BITS TO ANUM HEX      " H END-IF
    MOVE FUNCTION DISPLAY-OF(FUNCTION CONVERT(BT ANY NAT HEX)) TO H
    MOVE FUNCTION LENGTH(FUNCTION CONVERT(BT ANY NAT HEX)) TO L
    MOVE FUNCTION LENGTH(FUNCTION CONVERT(NA1 ANY NAT HEX)) TO L1
    IF H (1:1) = "C" AND H (2:L - 1) = ALL "0" AND L = L1
        DISPLAY "BITS TO NAT HEX       OK"
    ELSE DISPLAY "BITS TO NAT HEX       " H END-IF
*> The usages
    IF FUNCTION CONVERT(BI ANY ANUM HEX)
            = FUNCTION CONVERT(GB ANY ANUM HEX)
            AND FUNCTION LENGTH(FUNCTION CONVERT(BI ANY ANUM HEX))
                = 2 * FUNCTION BYTE-LENGTH(BI)
        DISPLAY "ANY OF BINARY         OK"
    ELSE DISPLAY "ANY OF BINARY         WRONG" END-IF
    IF FUNCTION CONVERT(PK ANY ANUM HEX)
            = FUNCTION CONVERT(GP ANY ANUM HEX)
            AND FUNCTION LENGTH(FUNCTION CONVERT(PK ANY ANUM HEX))
                = 2 * FUNCTION BYTE-LENGTH(PK)
        DISPLAY "ANY OF PACKED-DECIMAL OK"
    ELSE DISPLAY "ANY OF PACKED-DECIMAL WRONG" END-IF
    IF FUNCTION CONVERT(NN ANY ANUM HEX)
            = FUNCTION CONVERT(GN ANY ANUM HEX)
            AND FUNCTION LENGTH(FUNCTION CONVERT(NN ANY ANUM HEX))
                = 2 * FUNCTION BYTE-LENGTH(NN)
        DISPLAY "ANY OF NATIONAL       OK"
    ELSE DISPLAY "ANY OF NATIONAL       WRONG" END-IF
    MOVE SPACES TO GD
    IF FUNCTION CONVERT(BAD ANY ANUM HEX)
            = FUNCTION CONVERT("   " ANY ANUM HEX)
        DISPLAY "ANY OF SPACES         OK"
    ELSE DISPLAY "ANY OF SPACES         WRONG" END-IF
    STOP RUN.
