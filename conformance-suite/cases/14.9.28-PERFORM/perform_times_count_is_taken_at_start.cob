      *>--- conformance-case
      *> id: perform_times_count_is_taken_at_start
      *> rules: [2002-GR-14.8.27.3-7, 2014-GR-14.9.27.3-7,
      *>    GR-14.9.28.4-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.28.4 GR9 (§2014:14.9.27.3 GR7, §2002:14.8.27.3
      *> GR7): the statements are performed the number of times given
      *> by the value "at the start of the execution of the PERFORM
      *> statement"; where it "is equal to zero or is negative,
      *> control passes to the end of the PERFORM statement"; "a
      *> change to the contents of identifier-1 does not alter the
      *> number of times".
      *> N is 3 at the start and changes to 9 and then to 0 in the
      *> loop: three times. N is then 0, and -1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRFTIMES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC S9 VALUE 3.
       01 C PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM N TIMES
               ADD 1 TO C
               IF C = 1 MOVE 9 TO N ELSE MOVE 0 TO N END-IF
               DISPLAY "THREE TIMES"
           END-PERFORM
           PERFORM N TIMES DISPLAY "ZERO: WRONG" END-PERFORM
           DISPLAY "AFTER ZERO"
           MOVE -1 TO N
           PERFORM SHOW-P N TIMES
           DISPLAY "AFTER -1"
           STOP RUN.
       SHOW-P.
           DISPLAY "NEGATIVE: WRONG".
