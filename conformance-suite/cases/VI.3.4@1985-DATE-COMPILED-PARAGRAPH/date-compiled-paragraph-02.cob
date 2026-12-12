      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-SR-VI_3_4_3-1
      *> rules: [1985-SR-VI.3.4.3-1]
      *> accept: [85]
      *>---
      *> §1985:VI.3.4.3 SR1 (THE DATE-COMPILED PARAGRAPH). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. DCTEST.
000300 DATE-COMPILED. ANY CHARACTERS * / $ ; , ( ) + = < > ARE ALLOWED
000400     AND THIS COMMENT-ENTRY IS CONTAINED ON A SECOND LINE.
000500 ENVIRONMENT DIVISION.
000600 DATA DIVISION.
000700 PROCEDURE DIVISION.
000800 P1.
000900     DISPLAY "DATE-COMPILED OK".
001000     EXIT PROGRAM.
       END PROGRAM DCTEST.
      *>--- test
      *> id: pb5169-date-compiled-hyphen-continuation
      *> rules: [1985-SR-VI.3.4.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5169 - §1985:VI.3.4.3 SR1 words the DATE-COMPILED
      *> paragraph's rule as §1985:VI.3.2.1.2 SR1 does: "The continuation
      *> of the comment-entry by the use of the hyphen in the indicator
      *> area is not permitted" (cite.py --check: OK). COBOL7165.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5169B.
       DATE-COMPILED. TODAY, A DATE THAT IS BROKEN IN THE MIDDLE OF A WO
      -    RD AND CONTINUED WITH A HYPHEN.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "OK".
           STOP RUN.
