      *>--- conformance-case
      *> id: pb5852_move_sign_of_numeric_value_2023
      *> rules: [GR-14.9.25.4-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB5852, PB8560 - the sign of a MOVE whose result
      *> truncates to zero. §2023:14.9.25.4 GR6d.2.a (cite.py: OK):
      *> "the sign of the numeric value shall be represented in the
      *> receiving operand. If the sending operand is unsigned, the
      *> sign shall be positive." The numeric value is the SENDER's:
      *> it is what enters "Alignment of the numeric value by decimal
      *> point, any necessary zero filling, any truncation of digits"
      *> (GR6d, cite.py: OK), not their result. So a negative sender
      *> whose digits all truncate away stores a NEGATIVE zero, as at
      *> 85 (VI.6.19@1985-MOVE-STATEMENT/
      *> pb5852_move_sign_of_sending_operand). DERIVATION:
      *>  The lines edited by PIC +99 or 99+ show the value alone: '+'
      *>   is the symbol of a "Positive or zero value" (§2023:
      *>   13.18.40.5 Table 8), so a zero of either sign shows +00 or
      *>   00+. They hold the digits, not the sign: LIT->L, S3->L,
      *>   S3->T, L->L4, LOW->L3, INIT, FILE->L5, and POS->L5.
      *>  S3->P: a plain S99's sign representation is the implementor's
      *>   (13.18.52.4 GR4), so X is compared with XZ, the bytes of a
      *>   positive zero; the sender -100 is negative: [-0].
      *>  S1->L: -1 is not truncated: -01.
      *>  S3->U: an unsigned receiver takes "the absolute value of the
      *>   sending value" and no sign (GR6d.2.b): 00.
      *>  LIT-0: +00, the value of a zero of either sign; whether -0 is
      *>   a sign to carry is not decided (WiseOwl's choice, positive).
      *>  INIT: INITIALIZE REPLACING stores -100 by an implicit MOVE.
      *>  FILE: a group holding -00 and 00- is written and read back as
      *>   characters (a group move, GR4), and SIGN SEPARATE fixes the
      *>   characters + and - (§2023:13.18.52.4 GR6b): -0000-.
      *>  A negative zero's VALUE is zero: "Zero is considered a unique
      *>   value regardless of the sign" (§2023:8.8.4.2.4, cite.py:
      *>   OK), so L = 0 holds and L is ZERO, neither NEGATIVE nor
      *>   POSITIVE.
      *>  COMPUTE C = L stores the value of the expression, zero: +00;
      *>   ADD 1 TO L adds 1 to zero: +01.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5852M3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "pb5852.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  SFILE.
       01  SREC        PIC X(6).
       WORKING-STORAGE SECTION.
       01  L           PIC S99 SIGN LEADING SEPARATE.
       01  T           PIC S99 SIGN TRAILING SEPARATE.
       01  P           PIC S99.
       01  X REDEFINES P PIC XX.
       01  PZ          PIC S99 VALUE ZERO.
       01  XZ REDEFINES PZ PIC XX.
       01  S3          PIC S999 VALUE -100.
       01  S1          PIC S99 VALUE -1.
       01  L3          PIC S99 SIGN LEADING SEPARATE.
       01  L4          PIC S99 SIGN LEADING SEPARATE.
       01  L5          PIC S99 SIGN LEADING SEPARATE.
       01  U           PIC 99.
       01  G.
           05  G-L     PIC S99 SIGN LEADING SEPARATE.
           05  G-T     PIC S99 SIGN TRAILING SEPARATE.
       01  G2.
           05  G2-L    PIC S99 SIGN LEADING SEPARATE.
           05  G2-T    PIC S99 SIGN TRAILING SEPARATE.
       01  INI.
           05  INI-L   PIC S99 SIGN LEADING SEPARATE.
       01  C           PIC S99 SIGN LEADING SEPARATE.
       01  L-E PIC +99.
       01  T-E PIC 99+.
       01  L4-E PIC +99.
       01  L3-E PIC +99.
       01  U-E PIC Z9.
       01  L5-E PIC +99.
       01  INI-L-E PIC +99.
       01  C-E PIC +99.
       PROCEDURE DIVISION.
       P0.
           MOVE -100 TO L.
           MOVE L TO L-E
           DISPLAY "LIT->L  [" L-E "]".
           MOVE S3 TO L.
           MOVE L TO L-E
           DISPLAY "S3->L   [" L-E "]".
           MOVE S3 TO T.
           MOVE T TO T-E
           DISPLAY "S3->T   [" T-E "]".
           MOVE S3 TO P.
           IF X = XZ DISPLAY "S3->P   [+0]"
               ELSE DISPLAY "S3->P   [-0]".
           MOVE S1 TO L.
           MOVE L TO L-E
           DISPLAY "S1->L   [" L-E "]".
           MOVE S3 TO L.
           MOVE L TO L4.
           MOVE L4 TO L4-E
           DISPLAY "L->L4   [" L4-E "]".
           MOVE -0.4 TO L3.
           MOVE L3 TO L3-E
           DISPLAY "LOW->L3 [" L3-E "]".
           MOVE S3 TO U.
           MOVE U TO U-E
           DISPLAY "S3->U   [" U-E "]".
           MOVE 100 TO L5.
           MOVE L5 TO L5-E
           DISPLAY "POS->L5 [" L5-E "]".
           MOVE -0 TO L5.
           MOVE L5 TO L5-E
           DISPLAY "LIT-0   [" L5-E "]".
           INITIALIZE INI REPLACING NUMERIC DATA BY -100.
           MOVE INI-L TO INI-L-E
           DISPLAY "INIT    [" INI-L-E "]".
           MOVE S3 TO G-L G-T.
           OPEN OUTPUT SFILE.
           WRITE SREC FROM G.
           CLOSE SFILE.
           OPEN INPUT SFILE.
           READ SFILE INTO G2 AT END DISPLAY "NO RECORD".
           CLOSE SFILE.
           DISPLAY "FILE    [" G2 "]".
           MOVE G2-L TO L5.
           MOVE L5 TO L5-E
           DISPLAY "FILE->L5[" L5-E "]".
           IF L = 0 DISPLAY "L = 0" ELSE DISPLAY "L NOT = 0".
           IF L IS ZERO DISPLAY "L ZERO" ELSE DISPLAY "L NOT ZERO".
           IF L IS NEGATIVE DISPLAY "L NEGATIVE"
               ELSE DISPLAY "L NOT NEGATIVE".
           IF L IS POSITIVE DISPLAY "L POSITIVE"
               ELSE DISPLAY "L NOT POSITIVE".
           COMPUTE C = L.
           MOVE C TO C-E
           DISPLAY "COMPUTE [" C-E "]".
           ADD 1 TO L.
           MOVE L TO L-E
           DISPLAY "ADD 1   [" L-E "]".
           STOP RUN.
