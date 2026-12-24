      *>--- conformance-case
      *> id: pb9222_inline_perform_closed
      *> rules: [FMT-14.9.28.2]
      *> accept: {from: 85}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.28.2 requires END-PERFORM of the inline PERFORM; the
      *> END-IF of an IF stands in brackets, so a period ends an IF
      *> without it. Line 1: the closed PERFORM inside a closed IF adds
      *> 1 until N is above 3. Line 2: the IF that a period ends.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9222C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           IF N = 1
               PERFORM UNTIL N > 3
                   ADD 1 TO N
               END-PERFORM
           END-IF.
           DISPLAY N.
           IF N = 4 DISPLAY "FOUR" ELSE DISPLAY "OTHER".
           STOP RUN.
