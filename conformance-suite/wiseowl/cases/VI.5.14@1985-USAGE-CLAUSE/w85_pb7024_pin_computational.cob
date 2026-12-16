      *>--- conformance-case
      *> id: w85_pb7024_pin_computational
      *> rules: [1985-GR-VI.5.14.4-4]
      *> accept: [85, 2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7024: NOT PORTABLE. The row is implementor-only:
      *> "Each implementor specifies the precise effect of the USAGE IS
      *> COMPUTATIONAL clause upon the alignment and representation of
      *> the data item in the storage of the computer, including the
      *> representation of any algebraic sign, and upon the range of
      *> values that the data item can hold" (§1985:VI.5.14.4 GR4). This
      *> test pins WiseOwl's own choice: COMPUTATIONAL is USAGE BINARY
      *> (docs/CONFORMANCE.md DOC-A.1-208), a two's-complement integer,
      *> most significant byte first, two bytes for four digits, no
      *> alignment (DOC-A.1-205), and its range is the PICTURE's.
      *>   RANGE: an S9(4) COMPUTATIONAL item holds 9999 and -9999;
      *>   ADD 1 to 9999 is a size error and leaves 9999; a MOVE of
      *>   12345 keeps the low-order four digits, 2345.
      *>   BYTES: through a REDEFINES the two bytes of 258 are 1 and 2
      *>   (ordinals 2 and 3), and of -2 are X'FF' and X'FE'; byte X'FF'
      *>   reads as HIGH-VALUE (ordinal 65536) and X'FE' as ordinal 255
      *>   (DOC-A.1-32).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85PCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  CU   PIC S9(4) USAGE IS COMPUTATIONAL.
       01  GX REDEFINES G.
           05  B1   PIC X.
           05  B2   PIC X.
       01  CE   PIC -(5)9.
       01  E    PIC ZZZZ9.
       PROCEDURE DIVISION.
       P0.
           MOVE 9999 TO CU.
           MOVE CU TO CE.
           DISPLAY "RANGE MAX " CE.
           MOVE -9999 TO CU.
           MOVE CU TO CE.
           DISPLAY "RANGE MIN " CE.
           MOVE 9999 TO CU.
           ADD 1 TO CU
               ON SIZE ERROR DISPLAY "RANGE ADD SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "RANGE ADD NO SIZE ERROR"
           END-ADD.
           MOVE CU TO CE.
           DISPLAY "RANGE AFTER ADD " CE.
           MOVE 12345 TO CU.
           MOVE CU TO CE.
           DISPLAY "RANGE MOVE 12345 " CE.
           MOVE 258 TO CU.
           COMPUTE E = FUNCTION ORD (B1).
           DISPLAY "BYTES 258 " E.
           COMPUTE E = FUNCTION ORD (B2).
           DISPLAY "BYTES 258 " E.
           MOVE -2 TO CU.
           COMPUTE E = FUNCTION ORD (B1).
           DISPLAY "BYTES -2 " E.
           COMPUTE E = FUNCTION ORD (B2).
           DISPLAY "BYTES -2 " E.
           STOP RUN.
