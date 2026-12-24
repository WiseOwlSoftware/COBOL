      *>--- conformance-case
      *> id: pb8560_move_sign_of_the_sender_2014
      *> rules: [2014-GR-14.9.24.3-6]
      *> accept: [2014]
      *> requires: [2014-A.3-9, 2014-A.3-17]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8560 - the sign of a MOVE whose result truncates to
      *> zero is the sender's.
      *> §2014:14.9.24.3 GR6d.2.a: "the sign of the numeric value shall
      *> be represented in the receiving operand. If the sending
      *> operand is unsigned, the sign shall be positive." The numeric
      *> value is the sender's: it is what enters "Alignment of the
      *> numeric value by decimal point, any necessary zero filling,
      *> any truncation of digits" (GR6d), not their result. So a
      *> negative sender whose digits all truncate away leaves a
      *> NEGATIVE zero.
      *> The signs are observed as CHARACTERS: SIGN IS SEPARATE fixes
      *> their position and the characters + and - (GR6 of the SIGN
      *> clause), and a group is displayed as it is stored. DERIVATION,
      *> line by line; SL is S99 LEADING, ST is S99 TRAILING:
      *>  ITEM     S999 -100: the digits 00, the sender's minus.
      *>  LITERAL  -100: the same. LOW -0.4: right truncation, the same.
      *>  BINARY, PACKED: the same value from another usage.
      *>  DE-EDIT  -100 in PIC -999 and 100CR in PIC 999CR are senders
      *>           whose de-edited numeric value is negative.
      *>  ON       a negative zero moved on is a negative sender.
      *>  HELD     the sender is a table element whose subscript is
      *>           also a receiver, evaluated once: each receiver takes
      *>           the element's sign.
      *>  UNSIGNED 100, and ZERO: a positive sign.
      *>  CORR, INIT, FILE: MOVE CORRESPONDING, INITIALIZE REPLACING,
      *>           WRITE FROM and READ INTO store by the MOVE rules.
      *>  VALUE    the value of a negative zero is zero.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8560M2014.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "pb8560.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  SFILE.
       01  SREC        PIC S99 SIGN LEADING SEPARATE.
       WORKING-STORAGE SECTION.
       01  S3          PIC S999 VALUE -100.
       01  B3          PIC S999 BINARY VALUE -100.
       01  P3          PIC S999 PACKED-DECIMAL VALUE -100.
       01  U3          PIC 999 VALUE 100.
       01  E1          PIC -999 VALUE "-100".
       01  E2          PIC 999CR VALUE "100CR".
       01  R.
           05  SL      PIC S99 SIGN LEADING SEPARATE.
           05  ST      PIC S99 SIGN TRAILING SEPARATE.
       01  R2.
           05  SL2     PIC S99 SIGN LEADING SEPARATE.
           05  ST2     PIC S99 SIGN TRAILING SEPARATE.
       01  TB.
           05  TE      PIC S99 SIGN LEADING SEPARATE OCCURS 3.
       01  K           PIC 9.
       01  GA.
           05  X1      PIC S999 VALUE -100.
           05  X2      PIC S999 VALUE -200.
       01  GB.
           05  X1      PIC S99 SIGN LEADING SEPARATE.
           05  X2      PIC S99 SIGN TRAILING SEPARATE.
       PROCEDURE DIVISION.
       P0.
           MOVE S3 TO SL ST.
           DISPLAY "ITEM     [" R "]".
           MOVE -100 TO SL ST.
           DISPLAY "LITERAL  [" R "]".
           MOVE -0.4 TO SL ST.
           DISPLAY "LOW      [" R "]".
           MOVE B3 TO SL ST.
           DISPLAY "BINARY   [" R "]".
           MOVE P3 TO SL ST.
           DISPLAY "PACKED   [" R "]".
           MOVE E1 TO SL.
           MOVE E2 TO ST.
           DISPLAY "DE-EDIT  [" R "]".
           MOVE SL TO SL2 ST2.
           DISPLAY "ON       [" R2 "]".
           MOVE 2 TO K.
           MOVE S3 TO TE(2).
           MOVE TE(K) TO K SL ST.
           DISPLAY "HELD     [" R "]" K.
           MOVE U3 TO SL ST.
           DISPLAY "UNSIGNED [" R "]".
           MOVE ZERO TO SL ST.
           DISPLAY "ZERO     [" R "]".
           MOVE CORRESPONDING GA TO GB.
           DISPLAY "CORR     [" GB "]".
           INITIALIZE R REPLACING NUMERIC DATA BY -100.
           DISPLAY "INIT     [" R "]".
           OPEN OUTPUT SFILE.
           WRITE SREC FROM S3.
           CLOSE SFILE.
           MOVE 1 TO SL ST.
           OPEN INPUT SFILE.
           READ SFILE INTO ST AT END DISPLAY "NO RECORD".
           CLOSE SFILE.
           DISPLAY "FILE     [" R "]".
           MOVE S3 TO SL2.
           IF SL2 = 0 AND SL2 IS ZERO AND SL2 IS NOT NEGATIVE
               DISPLAY "VALUE    [ZERO]"
           ELSE
               DISPLAY "VALUE    [NOT ZERO]".
           STOP RUN.
