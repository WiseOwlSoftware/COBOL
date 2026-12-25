      *>--- conformance-case
      *> id: flag_85_all_divide_with_remainder
      *> rules: [2002-GR-7.2.11.3-4, 2014-GR-7.3.12.3-4]
      *> accept: [2002, 2014]
      *> flag: {kind: directive, at: [2002, 2014]}
      *> control: flag_85_all_divide_with_remainder_control
      *> source-format: fixed
      *>---
      *> §2002:7.2.11.3 GR4 (§2014:7.3.12.3 GR4) a: "ALL: All of the
      *> options apply." d: "In a DIVIDE statement with the REMAINDER
      *> phrase", an unsigned quotient with a signed divisor or
      *> dividend is flagged.
      *> The statement has the REMAINDER phrase. The control,
      *> flag_85_all_divide_with_remainder_control, has the same
      *> directive, and its marked line does not meet the condition.
      *> Fails if the marked line is not flagged, or if the one of the
      *> control is flagged too: a compiler that flags every such line,
      *> or that leaves the option out of ALL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BF23.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DA PIC S99 VALUE 17.
       01 DB PIC 99 VALUE 5.
       01 DQ PIC 99.
       01 DR PIC 99 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
       >>FLAG-85 ALL ON
<<         DIVIDE DA BY DB GIVING DQ REMAINDER DR
           IF DQ = 3 AND DR = 2
               DISPLAY "3 2"
           ELSE
               DISPLAY "WRONG"
           END-IF
           STOP RUN.
