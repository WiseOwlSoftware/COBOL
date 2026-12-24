      *>--- conformance-case
      *> id: pb9222-inline-perform-not-closed
      *> rules: [FMT-14.9.28.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.28.2 prints END-PERFORM of the inline PERFORM
      *> outside brackets, so it is required. The PERFORM of line 19
      *> is not closed before the END-IF of the IF around it, and the
      *> period after the END-IF is right (kb/Work PB9222).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9222N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           IF N = 1
               PERFORM UNTIL N > 3
                   ADD 1 TO N
           END-IF.
           DISPLAY N.
           STOP RUN.
