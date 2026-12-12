      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2rnd03-random-alphanumeric-seed
      *> rules: [2002-AR-15.62.2-1]
      *> portable: unverified
      *>---
      *> §2002:15.62.2 AR1 - "Argument-1 shall be of class numeric."
      *> A is PIC X(3), class alphanumeric (§2002:8.5.2 Table 3), so
      *> the reference must be refused at compile time.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RND03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A       PIC X(3) VALUE "100".
       01  R       PIC 9V9(9).
       PROCEDURE DIVISION.
       P-MAIN.
           COMPUTE R = FUNCTION RANDOM(A)
           STOP RUN.
      *>--- test
      *> id: g2rnd02-random-seed-class-and-domain
      *> rules: [2002-AR-15.62.2-1, 2002-AR-15.62.2-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:15.62.2 AR1 - "Argument-1 shall be of class numeric."
      *> §2002:15.62.2 AR2 - "If argument-1 is specified, it shall be
      *>   zero or a positive integer. It is used as the seed value to
      *>   generate a sequence of pseudo-random numbers."
      *> No pseudo-random value is displayed (§2002:15.62.3 RV3 leaves
      *> the sequences to the implementor); every line is a fact the
      *> 2002 rules fix:
      *> LIT..CD - a class-numeric seed of value 7 in six shapes
      *>   (literal, binary item, packed item, arithmetic expression,
      *>   PIC 9 USAGE NATIONAL item - class numeric in 2002 by
      *>   §2002:8.5.2.9 GR1, kb/Work PB5625 reading B - and an
      *>   input-CD MESSAGE COUNT item) is accepted (AR1) and used as
      *>   the seed (AR2): AR3 starts a new sequence at each reference
      *>   with an argument and RV2 makes a given seed's sequence
      *>   always the same, so its first value equals that of
      *>   RANDOM(7), and RV1 puts it in [0, 1): "SAME". No exception
      *>   is raised for a legal seed, so W-RAISED stays N.
      *> ZERO - zero is a legal seed (AR2): RANDOM(0) twice is SAME.
      *> NEG - -1 is not "zero or a positive integer":
      *>   an incorrect argument value, so §2002:15.2 sets
      *>   EC-ARGUMENT-FUNCTION; checking is on (>>TURN), so the
      *>   declarative runs (§2002:14.8.45.3 GR3) and records the
      *>   exception-name (§2002:15.28.2 RV1); RESUME AT NEXT
      *>   STATEMENT returns after the COMPUTE (§2002:14.8.31.3 GR2):
      *>   "Y EC-ARGUMENT-FUNCTION".
      *> (A non-integer seed ITEM is refused at compile time instead:
      *> Table 22 of §2002:15.5 types the RANDOM argument Int1, and
      *> §2002:15.2 AR5 asks "an integer data item"; see g2rnd04.)
      *> A leg fails if a legal shape is refused, if a seed is not
      *> used (a different first value), if a legal seed raises, or
      *> if an illegal one does not.
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RND02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-BN  PIC S9(4) USAGE BINARY VALUE 7.
       01  W-PK  PIC S9(3) USAGE PACKED-DECIMAL VALUE 7.
       01  W-NN  PIC 9(3) USAGE NATIONAL VALUE 7.
       01  W-NEG PIC S9 VALUE -1.
       01  R1    PIC 9V9(9).
       01  R2    PIC 9V9(9).
       01  W-RAISED PIC X VALUE "N".
       01  ES    PIC X(20) VALUE SPACES.
       COMMUNICATION SECTION.
       CD  CDIN FOR INPUT
           MESSAGE COUNT IS IN-COUNT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           MOVE "Y" TO W-RAISED
           MOVE FUNCTION EXCEPTION-STATUS TO ES
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       P-MAIN.
           MOVE 7 TO IN-COUNT
           COMPUTE R1 = FUNCTION RANDOM(7)
           COMPUTE R2 = FUNCTION RANDOM(7)
           IF R1 = R2 AND R1 >= 0 AND R1 < 1
               DISPLAY "LIT=SAME " W-RAISED
           ELSE
               DISPLAY "LIT=DIFF " W-RAISED
           END-IF
           COMPUTE R1 = FUNCTION RANDOM(W-BN)
           COMPUTE R2 = FUNCTION RANDOM(7)
           IF R1 = R2 AND R1 >= 0 AND R1 < 1
               DISPLAY "ITEM=SAME " W-RAISED
           ELSE
               DISPLAY "ITEM=DIFF " W-RAISED
           END-IF
           COMPUTE R1 = FUNCTION RANDOM(W-PK)
           COMPUTE R2 = FUNCTION RANDOM(7)
           IF R1 = R2 AND R1 >= 0 AND R1 < 1
               DISPLAY "PACK=SAME " W-RAISED
           ELSE
               DISPLAY "PACK=DIFF " W-RAISED
           END-IF
           COMPUTE R1 = FUNCTION RANDOM(3 + 4)
           COMPUTE R2 = FUNCTION RANDOM(7)
           IF R1 = R2 AND R1 >= 0 AND R1 < 1
               DISPLAY "EXPR=SAME " W-RAISED
           ELSE
               DISPLAY "EXPR=DIFF " W-RAISED
           END-IF
           COMPUTE R1 = FUNCTION RANDOM(W-NN)
           COMPUTE R2 = FUNCTION RANDOM(7)
           IF R1 = R2 AND R1 >= 0 AND R1 < 1
               DISPLAY "NAT=SAME " W-RAISED
           ELSE
               DISPLAY "NAT=DIFF " W-RAISED
           END-IF
           COMPUTE R1 = FUNCTION RANDOM(IN-COUNT)
           COMPUTE R2 = FUNCTION RANDOM(7)
           IF R1 = R2 AND R1 >= 0 AND R1 < 1
               DISPLAY "CD=SAME " W-RAISED
           ELSE
               DISPLAY "CD=DIFF " W-RAISED
           END-IF
           COMPUTE R1 = FUNCTION RANDOM(0)
           COMPUTE R2 = FUNCTION RANDOM(0)
           IF R1 = R2 AND R1 >= 0 AND R1 < 1
               DISPLAY "ZERO=SAME " W-RAISED
           ELSE
               DISPLAY "ZERO=DIFF " W-RAISED
           END-IF
           MOVE "N" TO W-RAISED
           MOVE SPACES TO ES
           COMPUTE R1 = FUNCTION RANDOM(W-NEG)
           DISPLAY "NEG=" W-RAISED " " ES
           GOBACK.
       END PROGRAM G2RND02.
      *>--- test
      *> id: g2rnd04-random-noninteger-seed
      *> rules: [2002-AR-15.62.2-2]
      *> portable: unverified
      *>---
      *> §2002:15.62.2 AR2 - "If argument-1 is specified, it shall be
      *>   zero or a positive integer." Table 22 of §2002:15.5 types
      *> the argument Int1, and §2002:15.2 AR5 (type 5) asks "An
      *> arithmetic expression that will always result in an integer
      *> value or an integer data item". W-FR PIC 9V9 is not an
      *> integer data item, so the reference is refused at compile
      *> time (the run-time half, a negative integer, is g2rnd02 NEG).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RND04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-FR    PIC 9V9 VALUE 2.5.
       01  R       PIC 9V9(9).
       PROCEDURE DIVISION.
       P-MAIN.
           COMPUTE R = FUNCTION RANDOM(W-FR)
           STOP RUN.
      *>--- test
      *> id: g2rnd01-random-reseed
      *> rules: [2002-AR-15.62.2-3, 2002-RV-15.62.3-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:15.62 RANDOM, judged on the 2002 text at --std 2002. No
      *> pseudo-random value is displayed (the values are the
      *> implementor's); every line is an equality the 2002 rules fix.
      *> §2002:15.62.2 AR3 - "If a subsequent reference specifies
      *>   argument-1, a new sequence of pseudo-random numbers is started."
      *>   RESEED-7: after RANDOM(7) and two further draws, RANDOM(12345)
      *>   and two draws, a later RANDOM(7) starts 7's sequence again, so
      *>   its three draws (AR5: the bare references return the next
      *>   number of the current sequence) equal the first three. Were
      *>   the seed ignored on the later reference, S1 would be the next
      *>   number of the 12345 sequence and the line would read DIFFERENT.
      *>   RESEED-12345: the same for seed 12345 after the second 7.
      *> §2002:15.62.3 RV2 - "For a given seed value on a given
      *>   implementation, the sequence of pseudo-random numbers will
      *>   always be the same." SEED-EXPR-7: the seed written as the
      *>   expression SEED + 1 (value 7) yields 7's sequence; the
      *>   0-500 loop seeds each value twice and compares two draws:
      *>   MISMATCH=0.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RND01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SEED            PIC 9(5) VALUE 6.
       01  R1              PIC 9V9(9).
       01  R2              PIC 9V9(9).
       01  R3              PIC 9V9(9).
       01  S1              PIC 9V9(9).
       01  S2              PIC 9V9(9).
       01  S3              PIC 9V9(9).
       01  T1              PIC 9V9(9).
       01  T2              PIC 9V9(9).
       01  T3              PIC 9V9(9).
       01  U1              PIC 9V9(9).
       01  U2              PIC 9V9(9).
       01  U3              PIC 9V9(9).
       01  K               PIC 9(5).
       01  BAD             PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R1 = FUNCTION RANDOM (7)
           COMPUTE R2 = FUNCTION RANDOM
           COMPUTE R3 = FUNCTION RANDOM
           COMPUTE U1 = FUNCTION RANDOM (12345)
           COMPUTE U2 = FUNCTION RANDOM
           COMPUTE U3 = FUNCTION RANDOM
           COMPUTE S1 = FUNCTION RANDOM (7)
           COMPUTE S2 = FUNCTION RANDOM ( )
           COMPUTE S3 = FUNCTION RANDOM
           IF R1 = S1 AND R2 = S2 AND R3 = S3
              DISPLAY "RESEED-7=SAME"
           ELSE
              DISPLAY "RESEED-7=DIFFERENT"
           END-IF
           COMPUTE T1 = FUNCTION RANDOM (SEED + 1)
           COMPUTE T2 = FUNCTION RANDOM
           COMPUTE T3 = FUNCTION RANDOM
           IF R1 = T1 AND R2 = T2 AND R3 = T3
              DISPLAY "SEED-EXPR-7=SAME"
           ELSE
              DISPLAY "SEED-EXPR-7=DIFFERENT"
           END-IF
           COMPUTE S1 = FUNCTION RANDOM (12345)
           COMPUTE S2 = FUNCTION RANDOM
           COMPUTE S3 = FUNCTION RANDOM
           IF U1 = S1 AND U2 = S2 AND U3 = S3
              DISPLAY "RESEED-12345=SAME"
           ELSE
              DISPLAY "RESEED-12345=DIFFERENT"
           END-IF
           PERFORM VARYING K FROM 0 BY 1 UNTIL K > 500
              COMPUTE R1 = FUNCTION RANDOM (K)
              COMPUTE R2 = FUNCTION RANDOM
              COMPUTE S1 = FUNCTION RANDOM (K)
              COMPUTE S2 = FUNCTION RANDOM
              IF R1 NOT = S1 OR R2 NOT = S2
                 MOVE 1 TO BAD
              END-IF
           END-PERFORM
           DISPLAY "RESEED-0-500-MISMATCH=" BAD
           GOBACK.
       END PROGRAM G2RND01.
