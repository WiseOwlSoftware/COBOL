      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4729_sum_whose_alignment_leaves_the_integer_lane_85
      *> rules: [GR-8.8.1.2-6]
      *> portable: unverified
      *>---
      *> kb/Work PB4729 (review round 1, R1-7): the refused twin of pb4729_sum_whose_alignment_leaves_the_integer_lane. The program is
      *> witnessed against items of 19 to 31 digits, which COBOL-2002 introduced (ISO 8.3.3.3.2), so under --std 85 it is refused at the
      *> item and the lane is never reached.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4729AD85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D  PIC 9(19) VALUE 1000000000000000001.
       01 F  PIC 9V9(30) VALUE 1.010000000000000000000000000000.
       01 R2 PIC 9(9).
       PROCEDURE DIVISION.
           COMPUTE R2 = D + F
           DISPLAY "S1 " R2
           STOP RUN.
       END PROGRAM PB4729AD85.
      *>--- test
      *> id: pb4752_sum_with_an_unbounded_or_container_operand_leaves_the_lane_85
      *> rules: [GR-8.8.1.2-6]
      *> portable: unverified
      *>---
      *> kb/Work PB4752: the refused twin of pb4752_sum_with_an_unbounded_or_container_operand_leaves_the_lane. The program is
      *> witnessed against items of 19 to 31 digits, which COBOL-2002 introduced (ISO 8.3.3.3.2), so under --std 85 it is refused at the
      *> item and the lane is never reached.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4752AD85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D  PIC 9(19) VALUE 1000000000000000001.
       01 F  PIC 9V9(30) VALUE 1.010000000000000000000000000000.
       01 R1 PIC 9(19)V99.
       PROCEDURE DIVISION.
           COMPUTE R1 = FUNCTION INTEGER (D) + F
           DISPLAY "S1 " R1
           STOP RUN.
       END PROGRAM PB4752AD85.
      *>--- test
      *> id: pb5186_negative_base_integer_exponent_2002
      *> rules: [GR-8.8.1.2-6]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5186. ISO 2023 8.8.1.2 GR6c (the 2002 text, 8.8.1.1,
      *> the same): "If the value of an expression to be raised to a
      *> power is less than zero, the evaluation of the exponent shall
      *> result in an integer. Otherwise, the EC-SIZE-EXPONENTIATION
      *> exception condition is set to exist and the size error
      *> condition is raised" - whether or not a real result exists.
      *> The COBOL-85 rule, a size error only when no real number is
      *> the result, is pb5186_negative_base_real_root_85.
      *> Every non-integer exponent below takes the phrase and leaves
      *> R unchanged; an integer exponent written 1.0 is -32.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5186IE02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NB   PIC S99 VALUE -32.
       01  N40  PIC S99 VALUE -40.
       01  EX   PIC S9V9 VALUE 0.4.
       01  R    PIC S99V99 VALUE 77.
       01  RE   PIC -99.99.
       PROCEDURE DIVISION.
       P1.
           COMPUTE R ROUNDED = NB ** 0.2
               ON SIZE ERROR DISPLAY "SIZE ERROR 1"
           END-COMPUTE.
           MOVE R TO RE. DISPLAY RE.
           COMPUTE R ROUNDED = NB ** EX
               ON SIZE ERROR DISPLAY "SIZE ERROR 2"
           END-COMPUTE.
           MOVE R TO RE. DISPLAY RE.
           COMPUTE R ROUNDED = FUNCTION MAX (NB N40) ** 0.6
               ON SIZE ERROR DISPLAY "SIZE ERROR 3"
           END-COMPUTE.
           MOVE R TO RE. DISPLAY RE.
           COMPUTE R ROUNDED = NB ** 1.0
               ON SIZE ERROR DISPLAY "SIZE ERROR 4"
           END-COMPUTE.
           MOVE R TO RE. DISPLAY RE.
           GOBACK.
       END PROGRAM PB5186IE02.
