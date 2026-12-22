*>--- conformance-case
*> id: 2002-DOC-B_1-171
*> rules: [2002-DOC-B.1-171]
*> accept: [2002]
*> source-format: free
*>---
      *> §2002:13.16.58.3 GR13: representation and length are the
      *> implementor's; SIGNED and UNSIGNED lengths are the same.
      *> DOC-A.1-207 (with A.1 item 205's byte order): two's complement,
      *> big-endian, 2/4/8 bytes; FLOAT-SHORT binary32, FLOAT-LONG and
      *> FLOAT-EXTENDED binary64.  Each byte is shown as ORD - 1.
      *> 258 -> 01 02 (order) and -258 -> FE FE (two's complement) in 2
      *> bytes; -16843010 -> FE FE FE FE in 4 bytes; 258 in 8 bytes ->
      *> six 00, 01 02; 1.5 binary32 = 3F C0 00 00; binary64 = 3F F8 00.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2B1171.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 BS USAGE BINARY-SHORT SIGNED.
          05 F1 PIC X.
       01 G2.
          05 BL USAGE BINARY-LONG SIGNED.
          05 F2 PIC X.
       01 G3.
          05 BD USAGE BINARY-DOUBLE UNSIGNED.
          05 F3 PIC X.
       01 G4.
          05 FS USAGE FLOAT-SHORT.
          05 F4 PIC X.
       01 G5.
          05 FL USAGE FLOAT-LONG.
          05 F5 PIC X.
       01 G6.
          05 FE USAGE FLOAT-EXTENDED.
          05 F6 PIC X.
       01 X PIC X(9).
       01 O1 PIC 999.
       01 O2 PIC 999.
       01 O3 PIC 999.
       01 O4 PIC 999.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 258 TO BS
           MOVE G1 TO X
           PERFORM SHOW
           DISPLAY "BS " O1 " " O2
           MOVE -258 TO BS
           MOVE G1 TO X
           PERFORM SHOW
           DISPLAY "BS " O1 " " O2
           MOVE -16843010 TO BL
           MOVE G2 TO X
           PERFORM SHOW
           DISPLAY "BL " O1 " " O2 " " O3 " " O4
           MOVE 258 TO BD
           MOVE G3 TO X
           COMPUTE O1 = FUNCTION ORD(X(6:1)) - 1
           COMPUTE O2 = FUNCTION ORD(X(7:1)) - 1
           COMPUTE O3 = FUNCTION ORD(X(8:1)) - 1
           DISPLAY "BD " O1 " " O2 " " O3
           MOVE 1.5 TO FS
           MOVE G4 TO X
           PERFORM SHOW
           DISPLAY "FS " O1 " " O2 " " O3 " " O4
           MOVE 1.5 TO FL
           MOVE G5 TO X
           PERFORM SHOW
           DISPLAY "FL " O1 " " O2 " " O3 " " O4
           MOVE 1.5 TO FE
           MOVE G6 TO X
           PERFORM SHOW
           DISPLAY "FE " O1 " " O2 " " O3 " " O4
           STOP RUN.
       SHOW.
           COMPUTE O1 = FUNCTION ORD(X(1:1)) - 1
           COMPUTE O2 = FUNCTION ORD(X(2:1)) - 1
           COMPUTE O3 = FUNCTION ORD(X(3:1)) - 1
           COMPUTE O4 = FUNCTION ORD(X(4:1)) - 1.
