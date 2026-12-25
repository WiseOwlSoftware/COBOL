      *>--- conformance-case
      *> id: 2002-GR-14_5_3-1
      *> rules: [2002-GR-14.5.3-1, 2014-GR-14.6.3-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.5.3 rule 1 (§2014:14.6.3 likewise): under a PERFORM
      *> statement that causes iterative execution, control goes from
      *> the last paragraph of the range to the PERFORM statement and
      *> from there to the first statement of the first paragraph "for
      *> each iterative execution of the paragraph". The range is P1
      *> and P2. Fails if the second iteration starts at P2, or if
      *> control goes on to P3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM P1 THRU P2 2 TIMES
           DISPLAY "DONE"
           STOP RUN.
       P1.
           ADD 1 TO N
           MOVE N TO N-E
           DISPLAY "P1 " N-E.
       P2.
           MOVE N TO N-E
           DISPLAY "P2 " N-E.
       P3.
           DISPLAY "P3".
