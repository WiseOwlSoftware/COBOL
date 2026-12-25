      *>--- conformance-case
      *> id: e85-linage-counter-advancing-page
      *> rules: [1985-GR-VII.3.7.4-9, 1985-GR-VII.4.7.4-16,
      *>    1985-FMT-VII.4.7.2]
      *> accept: [85]
      *> requires: [A.3-37]
      *> source-format: fixed
      *>---
      *> §1985:VII.3.7.4 GR9c: "When the ADVANCING PAGE phrase of the
      *> WRITE statement is specified, the LINAGE-COUNTER is
      *> automatically reset to one", and with ADVANCING integer-1 it
      *> "is incremented by integer-1". GR9a: "A separate
      *> LINAGE-COUNTER is supplied for each file". P stands at line 4
      *> when AFTER ADVANCING PAGE sets its register to 1; Q, at line
      *> 2, is not touched. Again at line 6, BEFORE ADVANCING PAGE sets
      *> it to 1. A register that keeps counting shows 05 or 07.
      *> GR9d: "automatically set to one at the time an OPEN statement
      *> with the OUTPUT phrase is executed". Q is closed at line 2;
      *> after the second OPEN OUTPUT its register is 1. One that is
      *> set only when the program starts shows 02.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85C37.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "E85C37P.PRT".
           SELECT Q ASSIGN TO "E85C37Q.PRT".
       DATA DIVISION.
       FILE SECTION.
       FD  P
           LINAGE IS 20 LINES.
       01  P-R PIC X(4).
       FD  Q
           LINAGE IS 30 LINES.
       01  Q-R PIC X(4).
       WORKING-STORAGE SECTION.
       01  N-P PIC 99.
       01  N-Q PIC 99.
       01  X-P PIC XX.
       01  X-Q PIC XX.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT P Q.
           PERFORM SHOW-N.
           MOVE "BODY" TO P-R Q-R.
           WRITE P-R BEFORE ADVANCING 3 LINES.
           WRITE Q-R BEFORE ADVANCING 1 LINE.
           PERFORM SHOW-N.
           MOVE "BODY" TO P-R.
           WRITE P-R AFTER ADVANCING PAGE.
           PERFORM SHOW-N.
           MOVE "BODY" TO P-R.
           WRITE P-R AFTER ADVANCING 5 LINES.
           PERFORM SHOW-N.
           MOVE "BODY" TO P-R.
           WRITE P-R BEFORE ADVANCING PAGE.
           PERFORM SHOW-N.
           CLOSE P Q.
           OPEN OUTPUT P Q.
           PERFORM SHOW-N.
           CLOSE P Q.
           STOP RUN.
       SHOW-N.
           MOVE LINAGE-COUNTER OF P TO N-P.
           MOVE LINAGE-COUNTER OF Q TO N-Q.
           MOVE N-P TO X-P.
           MOVE N-Q TO X-Q.
           DISPLAY X-P " " X-Q.
