      *>--- conformance-case
      *> id: inline_perform_test_phrase_without_with
      *> rules: [FMT-14.9.28.2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:14.9.28.2, format 2 (inline): the word WITH of the TEST
      *> phrase is not underlined, so TEST may stand directly after
      *> PERFORM, in the until-phrase and in the varying-phrase. The
      *> earlier editions print the same format.
      *> Each condition is true before the first test, so TEST AFTER
      *> gives one execution of the statements and TEST BEFORE none
      *> (§2023:14.9.28.4 GR10). Fails if WITH is asked for, or if TEST
      *> is taken for a procedure-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRFTSTNW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 5.
       01  I PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM TEST AFTER UNTIL N > 3
               DISPLAY "UNTIL AFTER"
           END-PERFORM.
           PERFORM TEST BEFORE UNTIL N > 3
               DISPLAY "UNTIL BEFORE"
           END-PERFORM.
           PERFORM TEST AFTER VARYING I FROM 9 BY 1 UNTIL I > 5
               DISPLAY "VARYING AFTER"
           END-PERFORM.
           PERFORM TEST BEFORE VARYING I FROM 9 BY 1 UNTIL I > 5
               DISPLAY "VARYING BEFORE"
           END-PERFORM.
           DISPLAY "END".
           STOP RUN.
