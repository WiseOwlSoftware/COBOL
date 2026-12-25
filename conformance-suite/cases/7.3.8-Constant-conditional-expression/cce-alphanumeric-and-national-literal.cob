      *>--- conformance-case
      *> id: cce-alphanumeric-and-national-literal
      *> rules: [SR-7.3.8.2-1, 2002-SR-7.2.7.1-1, 2014-SR-7.3.7.1-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: cce_national_and_boolean_literals
      *> source-format: fixed
      *>---
      *> §2023:7.3.8.2 SR1 a) 1 (§2014:7.3.7.1, §2002:7.2.7.1): "The
      *> operands shall be of the same category." One is alphanumeric and
      *> one national.
      *> Fails if only numeric operands are told from the others, as in a
      *> relation condition at run time.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CCEALNA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE C-V AS 1
       >>IF C-V = 1
           DISPLAY "ONE"
       >>END-IF
<<     >>IF "A" = N"A"
           DISPLAY "SAME"
       >>END-IF
       >>IF N"A" NOT = N"B"
           DISPLAY "OTHER"
       >>END-IF
       >>IF B"1"
           DISPLAY "TRUE"
       >>END-IF
           STOP RUN.
