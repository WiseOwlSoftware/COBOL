      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-linage-write
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-I-O-LINAGE, what the WRITE that finds a page of 0 lines
      *>   has written. The page values are taken when a new page
      *>   begins: at an ADVANCING PAGE, and at the line that passes
      *>   the page.
      *> AFTER ADVANCING begins the page before it writes, so its
      *>   line is not in the file. A WRITE without the phrase is
      *>   AFTER ADVANCING 1 LINE.
      *> BEFORE ADVANCING writes its line first, so the line is in
      *>   the file.
      *> Each case writes "one", sets the page to 0 lines, writes
      *>   "two" and then "end", and reads the letters of the file
      *>   back.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63LW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT Q ASSIGN TO "d14a63lw.dat" FILE STATUS IS S.
           SELECT U ASSIGN TO "d14a63lw.dat" FILE STATUS IS S.
       DATA DIVISION.
       FILE SECTION.
       FD Q LINAGE IS N LINES.
       01 QR PIC X(3).
       FD U.
       01 UR PIC X.
       WORKING-STORAGE SECTION.
       01 S PIC XX.
       01 S2 PIC XX.
       01 N PIC 99.
       01 C PIC 9.
       01 LC PIC 99.
       01 K PIC 99.
       01 TXT PIC X(12).
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM ONE-CASE VARYING C FROM 1 BY 1 UNTIL C > 5.
           STOP RUN.
       ONE-CASE.
           MOVE 2 TO N.
           OPEN OUTPUT Q.
           WRITE QR FROM "one" AFTER ADVANCING 0 LINES.
           MOVE 0 TO N.
           EVALUATE C
             WHEN 1 WRITE QR FROM "two" BEFORE ADVANCING PAGE
             WHEN 2 WRITE QR FROM "two" AFTER ADVANCING PAGE
             WHEN 3 WRITE QR FROM "two" BEFORE ADVANCING 3 LINES
             WHEN 4 WRITE QR FROM "two" AFTER ADVANCING 3 LINES
             WHEN 5 WRITE QR FROM "two"
                    WRITE QR FROM "tri"
           END-EVALUATE.
           MOVE S TO S2.
           MOVE LINAGE-COUNTER TO LC.
           WRITE QR FROM "end".
           DISPLAY C " " S2 " " LC " " S WITH NO ADVANCING.
           CLOSE Q.
           DISPLAY " " S WITH NO ADVANCING.
           MOVE SPACES TO TXT.
           MOVE 0 TO K.
           OPEN INPUT U.
           PERFORM UNTIL S NOT = "00"
             READ U AT END CONTINUE
               NOT AT END
                 IF UR IS ALPHABETIC AND UR NOT = SPACE
                   ADD 1 TO K
                   MOVE UR TO TXT (K:1)
                 END-IF
             END-READ
           END-PERFORM.
           CLOSE U.
           DISPLAY " [" TXT "]".
