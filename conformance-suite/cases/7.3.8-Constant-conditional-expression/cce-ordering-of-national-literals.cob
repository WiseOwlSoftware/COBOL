      *>--- conformance-case
      *> id: cce-ordering-of-national-literals
      *> rules: [SR-7.3.8.2-1, 2002-SR-7.2.7.1-1, 2014-SR-7.3.7.1-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: cce_national_and_boolean_literals
      *> source-format: fixed
      *>---
      *> §2023:7.3.8.2 SR1 a) 2 (§2014:7.3.7.1, §2002:7.2.7.1): "If
      *> literals are specified and they are not numeric literals, the
      *> relational operator shall be" one of equality or inequality.
      *> Fails if the operator is checked for alphanumeric literals alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CCEORDN.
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
<<     >>IF N"A" < N"B"
           DISPLAY "OTHER"
       >>END-IF
       >>IF B"1"
           DISPLAY "TRUE"
       >>END-IF
           STOP RUN.
