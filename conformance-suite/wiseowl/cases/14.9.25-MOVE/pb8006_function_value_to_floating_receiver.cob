      *>--- conformance-case
      *> id: pb8006_function_value_to_floating_receiver
      *> rules: [GR-14.9.25.4-6, DOC-A.1-123, DOC-A.1-92]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB8006. A quotient in an argument of a function whose
      *> value a floating-point receiver takes keeps 34 significant
      *> digits at every magnitude (DOC-A.1-123), whichever statement
      *> hands the value over: COMPUTE, MOVE, INITIALIZE, a CALL
      *> argument, alone or with a receiver of another kind beside it.
      *> C70 is 2 to the power 70, so 1 / C70 is a binary64 value,
      *> 8.470329472543003E-22 in its shortest decimal, and the nearest
      *> binary64 of any 34-digit value of it.
      *> A MOVE that does not say its receiver is floating-point cuts
      *> the quotient at 14 decimals and stores 0; a COMPUTE or a MOVE
      *> with a fixed-point receiver beside it that does not say so
      *> keeps 24 or 52 decimals, and stores 0 for the quotient by the
      *> third power.
      *> The third power is 2 to the power -210,
      *> 6.077163357286271E-64.
      *> The edited receiver has 17 digits: 8.4703294725430033 of the
      *> exact 8.47032947254300339...E-22, truncated (14.9.25.4 GR6).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8006A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       01 C70 PIC 9(22) VALUE 1180591620717411303424.
       01 X PIC S9(5)V9(5).
       01 F FLOAT-LONG.
       01 G FLOAT-LONG.
       01 S FLOAT-SHORT.
       01 E PIC +9.9(16)E+99.
       01 GRP.
          05 GF FLOAT-LONG.
          05 GX PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE F = FUNCTION ABS (A / C70).
           DISPLAY "COMPUTE    " F.
           MOVE FUNCTION ABS (A / C70) TO F.
           DISPLAY "MOVE       " F.
           MOVE FUNCTION MAX (A / C70 0) TO F.
           DISPLAY "MAX        " F.
           MOVE FUNCTION SQRT (A / C70 / C70) TO F.
           DISPLAY "SQRT       " F.
           MOVE FUNCTION ABS (FUNCTION MAX (A / C70 0)) TO F.
           DISPLAY "NESTED     " F.
           MOVE FUNCTION ABS (A / C70) TO S.
           DISPLAY "SHORT      " S.
           MOVE FUNCTION ABS (A / C70) TO E.
           DISPLAY "EDITED     " E.
           MOVE 7 TO F G X.
           MOVE FUNCTION ABS (A / C70 / C70 / C70) TO F X G.
           DISPLAY "MOVE SET   " F " " G " " X.
           MOVE 7 TO F X.
           COMPUTE F X = FUNCTION ABS (A / C70 / C70 / C70).
           DISPLAY "COMPUTE SET" " " F " " X.
           INITIALIZE GRP REPLACING NUMERIC DATA
               BY FUNCTION ABS (A / C70).
           DISPLAY "INITIALIZE " GF " " GX.
           CALL "PB8006B" AS NESTED USING
               BY CONTENT FUNCTION ABS (A / C70).
      *> An integer argument keeps no fraction, so the receiver changes
      *> nothing (the control).
           MOVE FUNCTION MOD (FUNCTION INTEGER (A / C70) 7) TO F.
           DISPLAY "INTEGER    " F.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8006B.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P FLOAT-LONG.
       PROCEDURE DIVISION USING P.
       MAIN-P.
           DISPLAY "CALL       " P.
           GOBACK.
       END PROGRAM PB8006B.
       END PROGRAM PB8006A.
