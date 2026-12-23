      *>--- conformance-case
      *> id: pb7604-if-next-sentence-with-end-if
      *> rules: [FMT-14.9.19.2, 2002-FMT-14.8.18.1, 2014-FMT-14.9.18.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7604. ISO/IEC 1989:2023 14.9.19.2 prints two formats:
      *> Format 1 (delimited) ends in END-IF and takes statement-1 and
      *> statement-2 only; Format 2 (historic) takes NEXT SENTENCE and
      *> has no END-IF. 14.8.18.1 of 2002 and 14.9.18.1 of 2014 print
      *> the same two. So the first IF (THEN arm) and the second (ELSE
      *> arm) are refused, COBOL7486. The third, NEXT SENTENCE with no
      *> END-IF, is Format 2 and draws only the archaic warning.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7604IF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P1.
           IF A = 1 NEXT SENTENCE END-IF
           DISPLAY "SKIPPED".
           IF A = 2 DISPLAY "TWO" ELSE NEXT SENTENCE END-IF
           DISPLAY "SKIPPED".
           IF A = 1 NEXT SENTENCE ELSE DISPLAY "NOT ONE".
           DISPLAY "NEXT".
           STOP RUN.
