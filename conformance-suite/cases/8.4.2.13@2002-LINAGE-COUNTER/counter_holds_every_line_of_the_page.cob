      *>--- conformance-case
      *> id: counter_holds_every_line_of_the_page
      *> rules: [2002-GR-8.4.2.13.3-1]
      *> accept: [2002]
      *> requires: [A.3-37]
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.13.3 GR1: LINAGE-COUNTER is an unsigned
      *> integer item of class numeric "whose size is equal to the
      *> page size specified in the LINAGE clause", so it holds
      *> each line number of its page, here up to 1200, where file
      *> B's has pages of 5.
      *> §2002:13.16.32.3 GR7: OPEN OUTPUT sets it to 1 and each
      *> WRITE adds the lines advanced: 1, then 91, 1090 and 1200.
      *> As a numeric item it is a sending operand of a MOVE and an
      *> operand of arithmetic: twice 1200 is 2400. B's counter has
      *> its own value, 1 then 4.
      *> Fails if the counter is cut to three digits, is not
      *> numeric, or is one for both files.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINCTR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT A ASSIGN TO "LINCTRA.DAT".
           SELECT B ASSIGN TO "LINCTRB.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  A LINAGE IS 1200 LINES.
       01  AR PIC X(4).
       FD  B LINAGE IS 5 LINES.
       01  BR PIC X(4).
       WORKING-STORAGE SECTION.
       01  E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT A B
           PERFORM SHOW-A
           MOVE "LINE" TO AR BR
           WRITE AR AFTER ADVANCING 90 LINES
           PERFORM SHOW-A
           WRITE AR AFTER ADVANCING 999 LINES
           PERFORM SHOW-A
           WRITE AR AFTER ADVANCING 110 LINES
           PERFORM SHOW-A
           COMPUTE E = LINAGE-COUNTER IN A * 2
           DISPLAY "TWICE " E
           MOVE LINAGE-COUNTER IN B TO E
           DISPLAY "B " E
           WRITE BR AFTER ADVANCING 3 LINES
           MOVE LINAGE-COUNTER IN B TO E
           DISPLAY "B " E
           CLOSE A B
           STOP RUN.
       SHOW-A.
           MOVE LINAGE-COUNTER OF A TO E
           DISPLAY "A " E.
