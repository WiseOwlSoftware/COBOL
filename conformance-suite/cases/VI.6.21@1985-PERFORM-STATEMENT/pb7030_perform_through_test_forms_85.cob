      *>--- conformance-case
      *> id: pb7030_perform_through_test_forms_85
      *> rules: [1985-FMT-VI.6.21.2, 2014-FMT-14.9.27.1,
      *>    2002-FMT-14.8.27.1, FMT-14.9.28.2, GR-14.6.3-1,
      *>    2014-GR-14.6.3-1, 2002-GR-14.5.3-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §1985:VI.6.21.2 - the words THROUGH and THRU are alternatives
      *> in every format of PERFORM, and WITH of WITH TEST BEFORE or
      *> AFTER is an optional word. P-A adds 1 to CNT and P-B adds 10,
      *> so each pass through P-A THRU P-B adds 11. CNT starts at 0.
      *> L1 (format 2, THROUGH): PERFORM P-A THROUGH P-B 2 TIMES, 22.
      *> L2 (format 3, WITH omitted, THRU): TEST BEFORE UNTIL CNT > 20
      *> tests first: 0, then 11, then 22 is over 20, so two passes, 22.
      *> L3 (format 3, WITH TEST AFTER, THROUGH): one pass, then the
      *> test CNT > 5 is true: 11. L4 (format 4, WITH omitted, TEST
      *> AFTER, THRU, VARYING I FROM 1 BY 1 UNTIL I > 2): by
      *> §1985:VI.6.21.4 GR10d.2 the procedure runs once and then the
      *> condition is tested, and only a false condition increments I:
      *> passes for I 1, 2 and 3 (the test of I 3 is the true one), 33.
      *> L5 (format 4, WITH TEST BEFORE, THROUGH): the test comes first,
      *> so I 1 and 2 each pass once and I 3 ends it, 22.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7030AA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CNT PIC 99 VALUE 0.
       01  I PIC 9.
       01  CE PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM P-A THROUGH P-B 2 TIMES.
           MOVE CNT TO CE
           DISPLAY "L1 " CE.
           MOVE 0 TO CNT.
           PERFORM P-A THRU P-B TEST BEFORE UNTIL CNT > 20.
           MOVE CNT TO CE
           DISPLAY "L2 " CE.
           MOVE 0 TO CNT.
           PERFORM P-A THROUGH P-B WITH TEST AFTER UNTIL CNT > 5.
           MOVE CNT TO CE
           DISPLAY "L3 " CE.
           MOVE 0 TO CNT.
           PERFORM P-A THRU P-B TEST AFTER
               VARYING I FROM 1 BY 1 UNTIL I > 2.
           MOVE CNT TO CE
           DISPLAY "L4 " CE.
           MOVE 0 TO CNT.
           PERFORM P-A THROUGH P-B WITH TEST BEFORE
               VARYING I FROM 1 BY 1 UNTIL I > 2.
           MOVE CNT TO CE
           DISPLAY "L5 " CE.
           STOP RUN.
       P-A.
           ADD 1 TO CNT.
       P-B.
           ADD 10 TO CNT.
