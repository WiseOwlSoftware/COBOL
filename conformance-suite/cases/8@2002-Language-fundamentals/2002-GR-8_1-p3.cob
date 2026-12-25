      *>--- conformance-case
      *> id: 2002-GR-8_1-p3
      *> rules: [2002-GR-8.1-p3, 2014-SR-8.3.2-8, 2002-SR-8.3.2-8]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.1 p3 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability rule: never DISPLAY an unedited numeric item;
      *> DISPLAY A (PIC 9(4)) has an implementor-defined device form. A
      *> goes through Z(3)9: 20 - 3 = 17 -> ' 17'; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHARREP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE ZERO.
       01 E PIC Z(3)9.
       01 B PIC X(10) VALUE "ABCDEFGHIJ".
       PROCEDURE DIVISION.
           COMPUTE A = (2 + 3) * 4 - 6 / 2 ** 1.
           MOVE A TO E.
           DISPLAY E.
           IF A > 10 AND A < 20 AND A = 17
               DISPLAY "OK1"
           END-IF.
           DISPLAY B(3:4).
           DISPLAY "X" , "Y" ; "Z".
           STOP RUN.
