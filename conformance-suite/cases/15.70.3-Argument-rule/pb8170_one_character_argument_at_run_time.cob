      *>--- conformance-case
      *> id: pb8170_one_character_argument_at_run_time
      *> rules: [AR-15.70.3-1, AR-15.26.3-2, AR-15.66.3-2,
      *>     2002-AR-15.57.2-1, 2002-AR-15.21.2-2, 2002-AR-15.53.2-2,
      *>    2014-AR-15.61.2-2, 2014-AR-15.65.2-1, 2014-AR-15.23.2-2]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> kb/Work PB8170 - three arguments that "shall be one character
      *> position in length" (ORD argument-1, §2002:15.57.2 AR1,
      *> §2014:15.65.2 AR1, §2023:15.70.3 AR1; DISPLAY-OF argument-2,
      *> §2002:15.21.2 AR2, §2014:15.23.2 AR2, §2023:15.26.3 AR2) or
      *> "one character in length" (NATIONAL-OF argument-2,
      *> §2002:15.53.2 AR2, §2014:15.61.2 AR2, §2023:15.66.3 AR2), and
      *> whose length only the run knows. An incorrect argument value
      *> sets EC-ARGUMENT-FUNCTION (§2002:15.2 p3, §2014:15.3 p5,
      *> §2023:15.3 AR14), fatal, so with checking on the USE
      *> procedure runs once for each reference that breaks the rule,
      *> and never for one that obeys it. The argument is
      *>   RM   a reference modification of a computed length,
      *>        1 (obeys) and 2 (breaks)
      *>   ODO  a group whose only subordinate is a table with
      *>        OCCURS 0 TO 5 DEPENDING ON CNT: at 1 (obeys), at 0 the
      *>        zero-length item of §2002:8.5.4 GR1 (breaks), and at 3
      *>        (breaks)
      *>   FUN  a function whose result is as long as its argument
      *>   ANY  an ANY LENGTH item of a contained program, as long as
      *>        the argument of the CALL
      *> The legs show no value a breach returns. The alphanumeric
      *> program collating sequence is STANDARD-1, ISO/IEC 646, where
      *> "a" is code 97, so a legal ORD of "a" is 98; the national one
      *> is a user alphabet. The legal conversions use basic letters,
      *> which correspond.
      *> A leg fails if the longer or empty argument is accepted (no
      *> RAISED) or if a legal one raises.
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8170A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE FOR ALPHANUMERIC IS S1
                                      FOR NATIONAL IS NBA.
       SPECIAL-NAMES.
           ALPHABET S1 FOR ALPHANUMERIC IS STANDARD-1
           ALPHABET NBA FOR NATIONAL IS N"B" N"A" N"C".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NN     PIC N(3) VALUE N"ABC".
       01  A      PIC X(4) VALUE "abcd".
       01  W1     PIC X VALUE "a".
       01  W2     PIC X(2) VALUE "ab".
       01  L      PIC 9 VALUE 1.
       01  CNT    PIC 9 VALUE 1.
       01  G.
           05  E  PIC X OCCURS 0 TO 5 DEPENDING ON CNT.
       01  R      PIC X(3).
       01  RN     PIC N(3).
       01  O      PIC 9(9).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "  RAISED".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "ORD RM 1".
           IF FUNCTION ORD(A(1:L)) = 98 DISPLAY "  98".
           DISPLAY "DISPLAY-OF RM 1".
           MOVE FUNCTION DISPLAY-OF(NN A(1:L)) TO R.
           DISPLAY "  " R.
           DISPLAY "NATIONAL-OF RM 1".
           MOVE FUNCTION NATIONAL-OF(A(1:3) NN(1:L)) TO RN.
           IF RN = N"abc" DISPLAY "  SAME".
           MOVE 2 TO L.
           DISPLAY "ORD RM 2".
           COMPUTE O = FUNCTION ORD(A(1:L)).
           DISPLAY "ORD NATIONAL RM 2".
           COMPUTE O = FUNCTION ORD(NN(1:L)).
           DISPLAY "DISPLAY-OF RM 2".
           MOVE FUNCTION DISPLAY-OF(NN A(1:L)) TO R.
           DISPLAY "NATIONAL-OF RM 2".
           MOVE FUNCTION NATIONAL-OF(A(1:3) NN(1:L)) TO RN.
           DISPLAY "ORD FUN 2".
           COMPUTE O = FUNCTION ORD(FUNCTION UPPER-CASE(A(1:L))).
           DISPLAY "NATIONAL-OF FUN 2".
           MOVE FUNCTION NATIONAL-OF(A(1:3)
               FUNCTION NATIONAL-OF(A(1:L))) TO RN.
           MOVE "a" TO E(1).
           DISPLAY "ORD ODO 1".
           IF FUNCTION ORD(G) = 98 DISPLAY "  98".
           DISPLAY "DISPLAY-OF ODO 1".
           MOVE FUNCTION DISPLAY-OF(NN G) TO R.
           DISPLAY "  " R.
           MOVE 0 TO CNT.
           DISPLAY "ORD ODO 0".
           COMPUTE O = FUNCTION ORD(G).
           DISPLAY "DISPLAY-OF ODO 0".
           MOVE FUNCTION DISPLAY-OF(NN G) TO R.
           MOVE 3 TO CNT.
           MOVE "abc" TO G.
           DISPLAY "ORD ODO 3".
           COMPUTE O = FUNCTION ORD(G).
           DISPLAY "DISPLAY-OF ODO 3".
           MOVE FUNCTION DISPLAY-OF(NN G) TO R.
           CALL "PB8170B" USING W1.
           CALL "PB8170B" USING W2.
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8170B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NB     PIC N(3) VALUE N"ABC".
       01  R      PIC X(3).
       01  O      PIC 9(9).
       01  LEN    PIC 9.
       01  LX REDEFINES LEN PIC X.
       LINKAGE SECTION.
       01  P      PIC X ANY LENGTH.
       PROCEDURE DIVISION USING P.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "  RAISED".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           COMPUTE LEN = FUNCTION LENGTH(P).
           DISPLAY "ORD ANY " LX.
           COMPUTE O = FUNCTION ORD(P).
           DISPLAY "DISPLAY-OF ANY " LX.
           MOVE FUNCTION DISPLAY-OF(NB P) TO R.
           GOBACK.
       END PROGRAM PB8170B.
       END PROGRAM PB8170A.
