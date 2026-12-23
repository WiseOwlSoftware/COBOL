      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-content
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-DATA-INCOMPATIBLE. GO TO DEPENDING ON an item whose content
      *>   is not numeric makes no transfer.
      *> EC-RANGE-PERFORM-VARYING. The AFTER phrase is as the FROM
      *>   phrase: from -1 to 1 the range is executed 3 times for each
      *>   value of the first index.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63B6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X3 PIC X(3) VALUE "A 2".
       01 N3 REDEFINES X3 PIC 9(3).
       01 T.
          05 E PIC 9 OCCURS 3 INDEXED BY IX.
       01 U.
          05 G PIC 9 OCCURS 3 INDEXED BY IY.
       01 V PIC S9 VALUE -1.
       01 C PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           GO TO P1 P2 DEPENDING ON N3.
           DISPLAY "NO TRANSFER".
           GO TO P3.
       P1.
           DISPLAY "FIRST".
       P2.
           DISPLAY "SECOND".
       P3.
           PERFORM A-P VARYING IX FROM 1 BY 1 UNTIL IX > 2
               AFTER IY FROM V BY 1 UNTIL IY > 1.
           DISPLAY "AFTER " C.
           STOP RUN.
       A-P.
           ADD 1 TO C.
