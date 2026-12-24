*>--- conformance-case
*> id: pb623_float_landing_exact_2002
*> rules: []
*> accept: [2002]
*> requires: [2002-B.3-5]
*> source-format: free
*> portable: unverified
*>---
*> NOT PORTABLE: A1, A2, B1 and B2 are the exact values of IEEE binary64 approximations, and the format of a
*>   FLOAT-LONG item is the implementor's (§2002:13.16.58.3 GR12); the test pins WiseOwl's binary64 choice.
      *> kb/Work PB623 — the COBOL-2002 leg of the exact binary64 landing: a float sender reaches a
      *> fixed-point receiver as its EXACT value, identically through the MOVE channel and the arithmetic
      *> channel. WiseOwl COBOL's determination is that same exact conversion, at every edition.
      *> The ROUNDED MODE IS legs live in the 2014/2023 twins -- the phrase is COBOL-2014+ (COBOL0803).
      *> Expected values are the EXACT expansions of the binary64 significands, not observations:
      *>   16331239353195370 = 8165619676597685 x 2                          -- exact
      *>   0.1 -> 3602879701896397 x 2^-55 = 0.10000000000000000555111512312578270211815834045410156250
      *>          at scale 19 -> 1000000000000000055 truncated; at scale 9 -> 100000000
      *>   1000000000 is exact, and lands in the trailing-P receiver P1 PIC 9(9)PP as the digits 010000000.
      *>          DISPLAY is none of the operations that use P1's algebraic value (§2002:13.16.38.3 GR13 a to d),
      *>          and its conversion to the device is the implementor's (§2002:14.8.10.3 GR1: "Any conversion of
      *>          data required between literal-1 or the data item referenced by identifier-1 and the hardware
      *>          device is defined by the implementor"). WiseOwl's documented conversion writes the zeros a
      *>          trailing P stands for (docs/conformance/7/DOC-A.1-56.md: `PIC 9(3)PP` holding 1200 shows
      *>          01200), so C2 shows 01000000000, as in the 2014 twin.
      *> The scaled receivers R1 and R2 are shown through the numeric-edited D1 and D2, since the device
      *> form of a V item is the implementor's (§2002:14.8.10.3 GR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB623F2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F1 USAGE FLOAT-LONG VALUE 16331239353195370.
       01 F2 USAGE FLOAT-LONG VALUE 0.1.
       01 F3 USAGE FLOAT-LONG VALUE 1000000000.
       01 F5 USAGE FLOAT-LONG VALUE -0.1.
       01 R1 PIC 9(28)V99.
       01 R2 PIC V9(19).
       01 P1 PIC 9(9)PP.
       01 E1 PIC -9.9(9).
       01 D1 PIC 9(28).99.
       01 D2 PIC .9(19).
       PROCEDURE DIVISION.
       MAIN.
           MOVE F1 TO R1
           MOVE R1 TO D1
           DISPLAY "A1=" D1
           COMPUTE R1 = F1
           MOVE R1 TO D1
           DISPLAY "A2=" D1
           MOVE F2 TO R2
           MOVE R2 TO D2
           DISPLAY "B1=" D2
           COMPUTE R2 = F2
           MOVE R2 TO D2
           DISPLAY "B2=" D2
           MOVE F3 TO P1
           DISPLAY "C2=" P1
           MOVE F5 TO E1
           DISPLAY "C3=" E1
           STOP RUN.
