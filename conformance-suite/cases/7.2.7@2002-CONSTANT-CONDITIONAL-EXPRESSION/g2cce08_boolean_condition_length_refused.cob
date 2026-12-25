      *>--- conformance-case
      *> id: g2cce08_boolean_condition_length_refused
      *> rules: [SR-7.3.8.2-1, 2002-SR-7.2.7.1-1, 2014-SR-7.3.7.1-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: cce_national_and_boolean_literals
      *> source-format: fixed
      *>---
      *> §2002:7.2.7.1 SR1 b) (§2014:7.3.7.1, §2023:7.3.8.2) - a boolean
      *> condition "as specified in 8.8.4.1.2", whose expression "shall
      *> reference only boolean items of length 1" (§2002:8.8.4.1.2.2 SR1);
      *> B"11" has two positions.
      *> Fails if any boolean literal is taken and is true when a bit is
      *> set.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CCE08.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE C-V AS 1
       >>IF C-V = 1
           DISPLAY "ONE"
       >>END-IF
       >>IF N"A" = N"A"
           DISPLAY "SAME"
       >>END-IF
       >>IF N"A" NOT = N"B"
           DISPLAY "OTHER"
       >>END-IF
<<     >>IF B"11"
           DISPLAY "TRUE"
       >>END-IF
           STOP RUN.
