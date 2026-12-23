      *>--- conformance-case
      *> id: pb8120_set_condition_name_order_fn
      *> rules: [GR-14.9.39.4-8, 2002-GR-14.8.35.3-7,
      *>    2014-GR-14.9.35.3-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8120. ISO 14.9.39.4 GR8 (2002 14.8.35.3 GR7, 2014
      *> 14.9.35.3 GR8): each condition-name is a separate SET
      *> statement. The second subscript is a function of E1(1),
      *> which the first of them sets. T: 3 + 1 is E1(4). F: 0 + 1 is
      *> E1(1), so only E1(1) changes. M: TO TRUE sets 3, so E1(4) is
      *> set to 0. I: MAX(3 2) is E1(3). A function evaluated at the
      *> start of the statement gives E1(2) in every line.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB8120CP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-P PIC 9.
       01 L-N PIC 9.
       PROCEDURE DIVISION USING L-P RETURNING L-N.
           ADD 1 L-P GIVING L-N
           GOBACK.
       END FUNCTION PB8120CP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8120CF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB8120CP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1.
          05 E1 PIC 9 OCCURS 4 VALUE 1.
             88 ON-1 VALUE 3 WHEN SET TO FALSE 0.
       PROCEDURE DIVISION.
           SET ON-1(1) ON-1(PB8120CP(E1(1))) TO TRUE
           DISPLAY "T=" T1
           MOVE "1111" TO T1
           SET ON-1(1) ON-1(PB8120CP(E1(1))) TO FALSE
           DISPLAY "F=" T1
           MOVE "1111" TO T1
           SET ON-1(1) TO TRUE ON-1(PB8120CP(E1(1))) TO FALSE
           DISPLAY "M=" T1
           MOVE "1111" TO T1
           SET ON-1(1) ON-1(FUNCTION MAX(E1(1) 2)) TO TRUE
           DISPLAY "I=" T1
           STOP RUN.
       END PROGRAM PB8120CF.
