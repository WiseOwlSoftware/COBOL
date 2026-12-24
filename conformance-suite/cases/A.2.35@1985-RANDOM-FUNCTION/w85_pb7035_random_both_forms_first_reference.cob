      *>--- conformance-case
      *> id: w85_pb7035_random_both_forms_first_reference
      *> rules: [1989-FMT-A.2.35.2, 1989-AR-A.2.35.3-3]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> 85-only witness (kb/Work PB7035): both forms of the RANDOM
      *> general format (§1989:A.2.35.2, FUNCTION RANDOM with and
      *> without ( argument-1 )), the first reference in the run unit
      *> naming no argument.
      *> §1989:A.2.35.3 AR3 "If the first reference to this function
      *> in the run unit does not specify argument-1, the seed value
      *> is defined by the implementor.", so only the range of the
      *> values is fixed: §1989:A.2.35.4 RV1 "The returned value is
      *> greater than or equal to zero and less than one." AR4 "In
      *> each case, subsequent references without specifying
      *> argument-1 return the next number in the current sequence."
      *> The first and second references name no argument and each
      *> returned value lies in 0 <= value < 1. A reference with the
      *> argument 3, taken twice, starts the same sequence again
      *> (§1989:A.2.35.4 RV2 "For a given seed value on a given
      *> implementation, the sequence of pseudo-random numbers will
      *> always be the same."), so both values are equal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85P7035Q.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R1 PIC 9V9(8).
       01  R2 PIC 9V9(8).
       PROCEDURE DIVISION.
       P1.
           COMPUTE R1 = FUNCTION RANDOM.
           IF R1 >= 0 AND R1 < 1
               DISPLAY "FIRST IN RANGE"
           ELSE
               DISPLAY "FIRST OUT OF RANGE".
           COMPUTE R2 = FUNCTION RANDOM.
           IF R2 >= 0 AND R2 < 1
               DISPLAY "NEXT IN RANGE"
           ELSE
               DISPLAY "NEXT OUT OF RANGE".
           COMPUTE R1 = FUNCTION RANDOM (3).
           COMPUTE R2 = FUNCTION RANDOM (3).
           IF R1 = R2
               DISPLAY "SAME SEED SAME VALUE"
           ELSE
               DISPLAY "SAME SEED DIFFERENT".
           STOP RUN.
