      *>--- conformance-case
      *> id: cce-data-name-operand
      *> rules: [SR-7.3.8.2-1, 2002-SR-7.2.7.1-1, 2014-SR-7.3.7.1-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: cce_national_and_boolean_literals
      *> source-format: fixed
      *>---
      *> §2023:7.3.8.2 SR1 a) (§2014:7.3.7.1, §2002:7.2.7.1): "A relation
      *> condition in which both operands are literals, arithmetic
      *> expressions containing only literal terms, or boolean expressions
      *> containing only literal terms." W-N names a data item and no
      *> compilation variable, so it stands for no literal.
      *> Fails if a word that no DEFINE directive names counts as zero or
      *> as false, or is given the value of the data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CCEDATN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE C-V AS 1
<<     >>IF W-N = 1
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
