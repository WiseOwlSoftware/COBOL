*>--- conformance-case
*> id: pb255_short_argument
*> rules: [RV-15.92.4-1, 2014-RV-15.85.3-1]
*> accept: {from: 2014}
*> source-format: free
*>---
      *> kb/Work PB255 - FUNCTION TEST-FORMATTED-DATETIME, ISO 15.92.4 r1.
      *>
      *> SHRT - AN ARGUMENT-2 SHORTER THAN THE FORMAT, docs/CONFORMANCE.md D-TFD1. 15.92.3 places no size rule
      *> on argument-2 and the compiler applies none, so the shape is reachable; 15.92.4 admits only "the
      *> ordinal character position at which the first error in argument-2 was detected" and when the data runs
      *> out there is no character IN ERROR to point at. D-TFD1 answers LENGTH(argument-2) + 1, on two grounds:
      *> the rule says the position AT WHICH the error was detected (15.93.4 r1 b) says "the position of the
      *> first character in error" when it means that), and 15.93.4 r1 c) is the standard's own answer for the
      *> same shape in the sibling TEST- function - an argument that is valid but incomplete returns
      *> "(FUNCTION LENGTH (argument-1) + 1)".
      *>   SHRT: "2005121" against 'YYYYMMDD'. Year "2005" and month "12" consume six characters; the day
      *>         subfield takes '1' (interval [10,19] straddles [1,31], nothing provable) and then the data is
      *>         exhausted at the eighth character position, so the answer is 7 + 1 = 8.
      *>
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB255SHRT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D-SHRT PIC X(7)  VALUE "2005121".
       01 W-R    PIC 9(3).
       01 W-R-E  PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE W-R =
               FUNCTION TEST-FORMATTED-DATETIME("YYYYMMDD" D-SHRT)
           MOVE W-R TO W-R-E
           DISPLAY "SHRT=" W-R-E
           STOP RUN.
