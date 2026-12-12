      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5891-degree-over-cap
      *> rules: [AR-15.3-6, AR-15.64.3-1]
      *> accept: [85, 2014, 2023]
      *>---
      *> kb/Work PB5891 refused (N ** 13 - N) / 13, whose degree
      *> passes the grid test's cap.
      *>
      *> kb/Work PB5889 (the ruling of 2026-11-21): the integer-
      *> argument screen refuses an argument only when it can name a
      *> value of the operands at which the expression is not an
      *> integer, and accepts the rest with a run-time check of the
      *> value. §2023:15.3 AR6 (cite.py --check): "An arithmetic
      *> expression that will always result in an integer value or an
      *> integer data item shall be specified"; §1989:A.2.2 AR4
      *> (cite.py --check) the same at COBOL-85.
      *>
      *> By Fermat's little theorem N ** 13 - N is a multiple of 13
      *> for every N, so the argument always results in an integer;
      *> the proof's cap leaves it undecided, and it is accepted and
      *> checked at run time. EXPECTED, with N = 2: (8192 - 2) / 13 =
      *> 630, MOD (630, 7) = 0.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5891A3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N  PIC 99 VALUE 2.
       01  R  PIC 9(18).
       01  R-E PIC ZZZZZZZZZZZZZZZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION MOD ((N ** 13 - N) / 13, 7).
           MOVE R TO R-E
           DISPLAY R-E.
           EXIT PROGRAM.
       END PROGRAM PB5891A3.
      *>--- test
      *> id: pb5891_p_scaled_exponent_85
      *> rules: [AR-15.3-6, AR-15.64.3-1]
      *> accept: [85, 2014, 2023]
      *>---
      *> kb/Work PB5891 review R2-2 (a wrong answer on main before
      *> it) - a power whose exponent is an integer BY VALUE is the
      *> exact power, whatever scale its carrier is written at.
      *>
      *> §2023:15.3 AR6 (cite.py --check): "An arithmetic
      *> expression that will always result in an integer value
      *> or an integer data item shall be specified". U PIC 99P
      *> VALUE 40 holds the integer 40 (its digit 4 times ten), so
      *> 3 ** U is the integer 3 ** 40 = 12157665459056928801, and
      *> FUNCTION MOD (3 ** U, 1000) is 801 (§2023:15.64.4 RV1).
      *> Before the fix the code generator asked for a scale-0
      *> exponent, took the binary64 approximation for the P-scaled
      *> one, stored 12157665459056929000 and gave MOD 768.
      *> At COBOL-85 a PICTURE holds at most 18 digits, so the
      *> 20-digit power is shown through MOD only (its twin at 2014
      *> and 2023 is pb5891_p_scaled_exponent).
      *> EXPECTED: A  801; Z PIC 9P VALUE 20 gives MOD (2 ** Z, 1000)
      *> = MOD (1048576, 1000) = 576 (B  576).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5891G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  U  PIC 99P VALUE 40.
       01  Z  PIC 9P VALUE 20.
       01  R  PIC 9(4).
       01  R-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION MOD (3 ** U, 1000).
           MOVE R TO R-E
           DISPLAY "A " R-E.
           COMPUTE R = FUNCTION MOD (2 ** Z, 1000).
           MOVE R TO R-E
           DISPLAY "B " R-E.
           EXIT PROGRAM.
       END PROGRAM PB5891G.
      *>--- test
      *> id: pb5889_run_time_check_unchecked
      *> rules: [AR-15.3-6, DOC-A.1-124]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5889 - an undecided integer argument with
      *> EC-ARGUMENT-FUNCTION checking off.
      *>
      *> §2023:15.3 AR14 (cite.py --check): with checking for
      *> EC-ARGUMENT-FUNCTION not enabled "the implementor defines
      *> the result of the function reference". WiseOwl COBOL's
      *> determination (docs/CONFORMANCE.md DOC-A.1-124) is the
      *> truncated integer, so the run goes on.
      *> EXPECTED: ORD ("B") is 67 in the native collating sequence,
      *> ORD ("B") / 2 is 33.5, its truncated integer 33, and
      *> MOD (33, 7) = 5 (AFTER 0005).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5889U.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A  PIC X VALUE "B".
       01  R  PIC 9(4).
       PROCEDURE DIVISION.
       P1.
           COMPUTE R = FUNCTION MOD (FUNCTION ORD (A) / 2, 7).
           DISPLAY "AFTER " R.
           GOBACK.
       END PROGRAM PB5889U.
