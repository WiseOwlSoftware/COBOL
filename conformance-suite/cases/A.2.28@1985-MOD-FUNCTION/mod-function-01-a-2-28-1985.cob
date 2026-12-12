      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_f33_07
      *> rules: [1989-AR-A.2.28.3-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.28.3 AR1 - argument-1 and argument-2 integers: signed
      *> integer data items (lines 1-4, the four rows of the §1989:A.2.28.4
      *> RV2 table), an integer expression (line 5) and an integer function
      *> (line 6, FUNCTION INTEGER). Values by RV1: a1 - a2 * INTEGER(a1/a2).
      *> A refusal of any integer form, or a wrong value, fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3307.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-P11 PIC S99 VALUE 11.
       01 W-M11 PIC S99 VALUE -11.
       01 W-P5 PIC S9 VALUE 5.
       01 W-M5 PIC S9 VALUE -5.
       01 W-A PIC 9 VALUE 9.
       01 W-R PIC S9.
       01 W-E PIC -9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W-R = FUNCTION MOD (W-P11 W-P5).
           MOVE W-R TO W-E.
           DISPLAY W-E.
           COMPUTE W-R = FUNCTION MOD (W-M11 W-P5).
           MOVE W-R TO W-E.
           DISPLAY W-E.
           COMPUTE W-R = FUNCTION MOD (W-P11 W-M5).
           MOVE W-R TO W-E.
           DISPLAY W-E.
           COMPUTE W-R = FUNCTION MOD (W-M11 W-M5).
           MOVE W-R TO W-E.
           DISPLAY W-E.
           COMPUTE W-R = FUNCTION MOD (W-A + 1, 4).
           MOVE W-R TO W-E.
           DISPLAY W-E.
           COMPUTE W-R = FUNCTION MOD (FUNCTION INTEGER (7.9) 3).
           MOVE W-R TO W-E.
           DISPLAY W-E.
           EXIT PROGRAM.
       END PROGRAM G85F3307.
      *>--- test
      *> id: g85_bf41_01
      *> rules: [1989-AR-A.2.28.3-2, 1989-RV-A.2.28.4-1, 1989-RV-A.2.28.4-2]
      *> accept: [85]
      *>---
      *> §1989:A.2.28.4 RV1 - MOD returns argument-1 - (argument-2 *
      *> FUNCTION INTEGER (argument-1 / argument-2)); INTEGER is the
      *> greatest integer not greater than its argument, so the
      *> result takes the sign of argument-2:
      *>   M1 MOD (11 5)      11 - 5 * 2             =  1
      *>   M2 MOD (-11 5)    -11 - 5 * (-3)          =  4
      *>   M3 MOD (11, -5)    11 - (-5) * (-3)       = -4
      *>   M4 MOD (-11, -5)  -11 - (-5) * 2          = -1
      *>   M5 MOD (-7 3)      -7 - 3 * (-3)          =  2
      *>   M6 MOD (25 D7)     25 - 7 * 3             =  4
      *>   M8 MOD (123456789 1000)                   = 789
      *>   M9 MOD (0 5)        0 - 5 * 0             =  0
      *> §1989:A.2.28.4 RV2 - M1-M4 are the four rows of the RV2 table
      *> (1, 4, -4, -1).
      *> §1989:A.2.28.3 AR2 - "The value of argument-2 must not be
      *> zero": every reference keeps argument-2 nonzero, including a
      *> negative literal (M3, M4) and a divisor computed at run time
      *> (M7: DV = 3 - 7 = -4, MOD (17 DV) = 17 - (-4) * (-5) = -3).
      *> A zero argument-2 is outside the permitted values and its
      *> result is undefined (§1989:A.2.2 AR4), so no line probes it.
      *> A leg fails on a truncating MOD (M2 would print -1, M3 1,
      *> M5 -1, M7 1), on a refused negative or computed divisor, or
      *> on a wrong table value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF4101.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N-11            PIC S99 VALUE -11.
       01  N-7             PIC S9 VALUE -7.
       01  D7              PIC 9 VALUE 7.
       01  DV              PIC S9 VALUE 0.
       01  M               PIC -9.
       01  BIG             PIC -999.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE M = FUNCTION MOD (11 5).
           DISPLAY "M1=" M.
           COMPUTE M = FUNCTION MOD (N-11 5).
           DISPLAY "M2=" M.
           COMPUTE M = FUNCTION MOD (11, -5).
           DISPLAY "M3=" M.
           COMPUTE M = FUNCTION MOD (N-11, -5).
           DISPLAY "M4=" M.
           COMPUTE M = FUNCTION MOD (N-7 3).
           DISPLAY "M5=" M.
           COMPUTE M = FUNCTION MOD (25 D7).
           DISPLAY "M6=" M.
           COMPUTE DV = 3 - 7.
           COMPUTE M = FUNCTION MOD (17 DV).
           DISPLAY "M7=" M.
           COMPUTE BIG = FUNCTION MOD (123456789 1000).
           DISPLAY "M8=" BIG.
           COMPUTE M = FUNCTION MOD (0 5).
           DISPLAY "M9=" M.
           EXIT PROGRAM.
       END PROGRAM G85BF4101.
      *>--- test
      *> id: g85_f38_02
      *> rules: [1989-FMT-A.2.28.2]
      *> accept: [85]
      *>---
      *> §1989:A.2.28.2 - the format FUNCTION MOD (argument-1
      *> argument-2), two arguments given as literals, as
      *> identifiers and as an arithmetic expression, is accepted at
      *> 85. The values are §1989:A.2.28.4 RV2's own table (11 5 -> 1,
      *> -11 5 -> 4, 11 -5 -> -4, -11 -5 -> -1) and RV1's definition
      *> for (2 + 15) 4 -> 1. A compiler that refuses the format, or
      *> binds the arguments in another order, fails a line. The
      *> integer function sits in an arithmetic expression only
      *> (§1985:IV.4.3.8.3.3 SR4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3802.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-P11       PIC S99 VALUE 11.
       01  W-N11       PIC S99 VALUE -11.
       01  W-P5        PIC S9  VALUE 5.
       01  W-N5        PIC S9  VALUE -5.
       01  W-R         PIC -9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W-R = FUNCTION MOD (11 5).
           DISPLAY "MOD 11 5 =" W-R.
           COMPUTE W-R = FUNCTION MOD (W-N11 W-P5).
           DISPLAY "MOD -11 5 =" W-R.
           COMPUTE W-R = FUNCTION MOD (W-P11 W-N5).
           DISPLAY "MOD 11 -5 =" W-R.
           COMPUTE W-R = FUNCTION MOD (W-N11 W-N5).
           DISPLAY "MOD -11 -5 =" W-R.
           COMPUTE W-R = FUNCTION MOD ((2 + 15) 4).
           DISPLAY "MOD 17 4 =" W-R.
           EXIT PROGRAM.
       END PROGRAM G85F3802.
      *>--- test
      *> id: g85_f38_03
      *> rules: [1989-FMT-A.2.28.2]
      *> portable: unverified
      *>---
      *> §1989:A.2.28.2 - the format requires exactly two arguments,
      *> FUNCTION MOD (argument-1 argument-2). The COMPUTE below
      *> gives one; a compiler that accepts it fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3803.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-R         PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W-R = FUNCTION MOD (11).
           DISPLAY W-R.
           STOP RUN.
      *>--- test
      *> id: 1989-GR-A_2_28_1-p1
      *> rules: [1989-GR-A.2.28.1-p1]
      *> accept: [85]
      *>---
      *> §1989:A.2.28.1 p1 (THE MOD FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-21.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S21MOD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(6)V9(6) VALUE 0.
       01 W PIC S9(6)V9(6) VALUE 0.
       01 X PIC X(30) VALUE SPACES.
       01 A1 PIC A(3) VALUE "DOG".
       01 A2 PIC A(3) VALUE "CAT".
       01 C1 PIC X VALUE LOW-VALUE.
       01 E PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       P-1.
           COMPUTE R = FUNCTION MOD(11 5).
           IF NOT (R = 1)
               DISPLAY "BAD MOD1" MOVE 1 TO E.
           COMPUTE R = FUNCTION MOD(-11 5).
           IF NOT (R = 4)
               DISPLAY "BAD MOD2" MOVE 1 TO E.
           COMPUTE R = FUNCTION MOD(11 -5).
           IF NOT (R = -4)
               DISPLAY "BAD MOD3" MOVE 1 TO E.
           COMPUTE R = FUNCTION MOD(-11 -5).
           IF NOT (R = -1)
               DISPLAY "BAD MOD4" MOVE 1 TO E.
           COMPUTE W = FUNCTION MOD(FUNCTION MOD(11 5) 3).
           IF NOT (W = 1)
               DISPLAY "BAD MOD5" MOVE 1 TO E.
           IF E = 0 DISPLAY "S21MOD OK" ELSE DISPLAY "S21MOD FAIL".
           EXIT PROGRAM.
       END PROGRAM S21MOD.
