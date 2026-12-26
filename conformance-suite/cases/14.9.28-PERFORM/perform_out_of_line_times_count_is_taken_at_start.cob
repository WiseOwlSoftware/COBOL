      *>--- conformance-case
      *> id: perform_out_of_line_times_count_is_taken_at_start
      *> rules: [2002-GR-14.8.27.3-7, 2014-GR-14.9.27.3-7,
      *>    GR-14.9.28.4-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.27.3 GR7 (§2014:14.9.27.3 GR7, §2023:14.9.28.4 GR9):
      *> "the specified set of statements is performed the number of
      *> times specified by integer-1 or by the value of the data item
      *> referenced by identifier-1 at the start of the execution of
      *> the PERFORM statement."
      *> The statement is out of line. N is 3 at the start; the
      *> performed procedure moves 5 to it the first time and 0 later.
      *> The procedure is performed three times. Fails if the loop
      *> compares its counter with N before each execution: then it
      *> ends after the second time.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRFOUTT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 3.
       01  C PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM BUMP-P N TIMES
           DISPLAY "END"
           STOP RUN.
       BUMP-P.
           ADD 1 TO C
           IF C = 1 MOVE 5 TO N ELSE MOVE 0 TO N END-IF
           DISPLAY "PERFORMED".
