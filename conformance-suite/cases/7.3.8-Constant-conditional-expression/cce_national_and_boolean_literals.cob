      *>--- conformance-case
      *> id: cce_national_and_boolean_literals
      *> rules: [SR-7.3.8.2-1, 2002-SR-7.2.7.1-1, 2014-SR-7.3.7.1-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.3.8.2 SR1 (§2014:7.3.7.1, §2002:7.2.7.1): well-formed
      *> constant conditional expressions, with a compilation variable,
      *> national literals and a boolean condition. The data item W-N is
      *> no part of them.
      *> The control of cce-data-name-operand,
      *> cce-alphanumeric-and-national-literal,
      *> cce-ordering-of-national-literals and
      *> g2cce08_boolean_condition_length_refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CCENATK.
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
       >>IF B"1"
           DISPLAY "TRUE"
       >>END-IF
           STOP RUN.
