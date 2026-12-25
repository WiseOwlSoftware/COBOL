      *>--- conformance-case
      *> id: g2-value-file-table-initialize
      *> rules: [2002-GR-13.16.61.3-2, 2002-GR-13.16.61.3-15,
      *>    2014-GR-13.4.3-1, 2014-GR-13.18.63.3-2,
      *>    2014-GR-13.18.63.3-15, GR-13.4.4-1, GR-13.18.63.4-2,
      *>    GR-13.18.63.4-15]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.3 GR2 (banded FORMATS 1 AND 2) - "In the file
      *> section, VALUE
      *> clauses take effect only during the execution of an INITIALIZE
      *> statement. The
      *> initial value of the data items in the file section is
      *> undefined." The record
      *> is given known content first (MOVE "zzzzzzzz") because its
      *> initial value is
      *> undefined and may not be asserted. INITIALIZE FREC ALL TO
      *> VALUE
      *> (§2002:14.8.19.3 GR5c.1 b., GR6 a) 3.) applies the format 2
      *> VALUE of T1 and
      *> the format 1 VALUE of E1. T1: "A" "B" FROM (1) with no TO runs
      *> to the
      *> maximum (GR14) giving A B A B; "C" FROM (2) runs 2..4 and, as
      *> the last
      *> FROM phrase (GR15), wins there: A C C C. E1 is E. Expected
      *> of T1 and E1 is ACCCE; every
      *> occurrence is keyed. T2: "C" FROM (3) TO (3), then "A" FROM
      *> (1), which runs to the maximum and, specified last, wins at
      *> element 3: A A A. A compiler that applies the phrases in the
      *> order of their subscripts gives A A C. So the result is
      *> [ACCCAAAE]. Fails if the file-section VALUE is
      *> ignored by INITIALIZE
      *> ([zzzzzzzz]) or the first FROM phrase wins.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2VAL05.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g2val05.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FREC.
           05 T1 PIC X OCCURS 4
              VALUES ARE "A" "B" FROM (1) "C" FROM (2).
           05 T2 PIC X OCCURS 3
              VALUES "C" FROM (3) TO (3) "A" FROM (1).
           05 E1 PIC X VALUE "E".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "zzzzzzzz" TO FREC
           DISPLAY "BEFORE=[" FREC "]"
           INITIALIZE FREC ALL TO VALUE
           DISPLAY "AFTER=[" FREC "]"
           CLOSE F
           STOP RUN.
