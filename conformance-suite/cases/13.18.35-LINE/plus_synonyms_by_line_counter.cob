      *>--- conformance-case
      *> id: plus_synonyms_by_line_counter
      *> rules: [SR-13.18.35.3-1, SR-13.18.37.3-2,
      *>    2002-SR-13.16.33.2-1, 2002-SR-13.16.35.2-2,
      *>    2014-SR-13.18.35.2-1, 2014-SR-13.18.37.2-2,
      *>    2014-FMT-13.18.37.1, 2002-FMT-13.16.35.1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.35.2 SR1 and §2014:13.18.37.2 SR2: "PLUS and + are
      *> synonyms." LINE-COUNTER is the number of the line printed
      *> last, and a relative NEXT GROUP adds its integer to it, so the
      *> two spellings move it alike: DE-1 prints line 1, the first
      *> detail line. DE-WORD and DE-SIGN each print two lines on and
      *> add three more, 5 in all: 6, then 11. Fails if + is refused,
      *> or moves the counter another way than PLUS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PLUSSYN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "plussyn.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  W-LINE PIC Z9.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 60 LINES.
       01  DE-1 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "1".
       01  DE-WORD TYPE DETAIL LINE NUMBER IS PLUS 2
           NEXT GROUP IS PLUS 3.
           03  COLUMN 1 PIC X VALUE "W".
       01  DE-SIGN TYPE DETAIL LINE NUMBER IS + 2
           NEXT GROUP IS + 3.
           03  COLUMN 1 PIC X VALUE "S".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R-1
           GENERATE DE-1
           MOVE LINE-COUNTER TO W-LINE
           DISPLAY "FIRST " W-LINE
           GENERATE DE-WORD
           MOVE LINE-COUNTER TO W-LINE
           DISPLAY "PLUS  " W-LINE
           GENERATE DE-SIGN
           MOVE LINE-COUNTER TO W-LINE
           DISPLAY "+     " W-LINE
           TERMINATE R-1
           CLOSE PRT
           STOP RUN.
