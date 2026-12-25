      *>--- conformance-case
      *> id: 2014-SR-13_18_40_2-6
      *> rules: [2014-SR-13.18.40.2-6, SR-13.18.40.3-6]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:13.18.40.2 SR6 (PICTURE clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> With the constant-name the picture is written with 64
      *> characters, one more than SR4 allows; with the length of its
      *> integer, 3, it is X(3) and 30 more X, 34 characters. So it is
      *> legal, and A has 33 character positions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CON31.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A-CONSTANT-NAME-OF-31-CHARS-XXX CONSTANT AS 3.
       01  A PIC
       X(A-CONSTANT-NAME-OF-31-CHARS-XXX)XXXXXXXXXXXXXXXXXXXXXXXXXXXXXX.
       01  L PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE ALL "Z" TO A.
           IF A = "ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ"
               DISPLAY "33 CHARACTERS OF Z"
           ELSE
               DISPLAY "A ?"
           END-IF.
           MOVE FUNCTION LENGTH(A) TO L.
           DISPLAY L.
           STOP RUN.
