*>--- conformance-case
*> id: pb6370_options_initialize_alias_nonzero_fill
*> rules: [GR-14.6.2.3.2-L2.1, GR-11.9.10.4-5]
*> accept: {from: 2023}
*> requires: [A.3-22]
*> source-format: free
*> portable: unverified
*>---
*> NOT PORTABLE: N1/M1 assume COMP is 2/4 pure-binary bytes and F1/F2 assume FLOAT-LONG is binary64; both representations are implementor-defined (§2023:13.18.60.4 GR6).
*> kb/Work PB6370 - OPTIONS INITIALIZE with a NON-ZERO fill reaches the canonical item and its REDEFINES alias alike
*> (ISO 1989:2023 14.6.2.3.2 GRL2.1: the storage of the section is set to the specified-fill-character; 11.9.10.4 GR5: the
*> character following 'TO' creates it). The fill X"01" puts the byte 0x01 in every storage byte, so each item holds the
*> value whose bytes are all 0x01 (a repeated byte reads the same in either byte order):
*>   USAGE INDEX, 8 bytes       0x0101010101010101 = 72340172838076673; I1 and I2 are equal, and I3 (PIC X(8), the same storage) reads 8 bytes 0x01
*>   PIC 9(4) COMP, 2 bytes     0x0101             = 257
*>   PIC 9(9) COMP, 4 bytes     0x01010101         = 16843009
*>   USAGE FLOAT-LONG, 8 bytes  the IEEE binary64 pattern 0x0101010101010101, about 7.7486E-304: not zero, positive, and
*>                              below 1E-300 (a program with no OPTIONS INITIALIZE holds zero in every one).
*> Each is read through the canonical name and through the REDEFINES alias.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB6370NZ.
OPTIONS.
    INITIALIZE WORKING-STORAGE SECTION TO X"01".
DATA DIVISION.
WORKING-STORAGE SECTION.
01 I1 USAGE INDEX.
01 I2 REDEFINES I1 USAGE INDEX.
01 I3 REDEFINES I1 PIC X(8).
01 F1 USAGE FLOAT-LONG.
01 F2 REDEFINES F1 USAGE FLOAT-LONG.
01 N1 PIC 9(4) COMP.
01 N2 REDEFINES N1 PIC 9(4) COMP.
01 M1 PIC 9(9) COMP.
01 M2 REDEFINES M1 PIC 9(9) COMP.
01 FB USAGE FLOAT-LONG VALUE 1.0E-300.
PROCEDURE DIVISION.
MAIN-PARA.
    IF I1 = I2 AND I3 = ALL X"01" DISPLAY "I-OK" ELSE DISPLAY "I-BAD" END-IF
    IF F1 > 0 AND F1 < FB DISPLAY "F1-OK" ELSE DISPLAY "F1-BAD" END-IF
    IF F2 > 0 AND F2 < FB DISPLAY "F2-OK" ELSE DISPLAY "F2-BAD" END-IF
    DISPLAY "N1=" N1 " N2=" N2
    DISPLAY "M1=" M1 " M2=" M2
    STOP RUN.
