      *>--- conformance-case
      *> id: flag_85_all_divide_with_remainder_control
      *> rules: [2002-GR-7.2.11.3-4, 2014-GR-7.3.12.3-4]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:7.2.11.3 GR4 (§2014:7.3.12.3 GR4) a: "ALL: All of the
      *> options apply." d: "In a DIVIDE statement with the REMAINDER
      *> phrase", an unsigned quotient with a signed divisor or
      *> dividend is flagged.
      *> The statement has no REMAINDER phrase; the signs are the same.
      *> The directive is the same: the control of
      *> flag_85_all_divide_with_remainder, which fails when the marked
      *> line is flagged here too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BF23C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DA PIC S99 VALUE 17.
       01 DB PIC 99 VALUE 5.
       01 DQ PIC 99.
       01 DR PIC 99 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-P.
       >>FLAG-85 ALL ON
<<         DIVIDE DA BY DB GIVING DQ
           IF DQ = 3 AND DR = 2
               DISPLAY "3 2"
           ELSE
               DISPLAY "WRONG"
           END-IF
           STOP RUN.
