      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VI_3_4_2
      *> rules: [1985-FMT-VI.3.4.2]
      *> accept: [85]
      *>---
      *> §1985:VI.3.4.2 (THE DATE-COMPILED PARAGRAPH). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DCTEST.
       DATE-COMPILED. THIS TEXT IS A COMMENT-ENTRY.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "DATE-COMPILED OK".
           EXIT PROGRAM.
       END PROGRAM DCTEST.
      *>--- test
      *> id: pb5168-date-compiled-header-without-period
      *> rules: [1985-FMT-VI.3.4.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5168 - §1985:VI.3.4.2 prints the paragraph as
      *> `DATE-COMPILED.` and §1985:IV.2.1.6 gives the separator period
      *> "the status of a required word" (cite.py --check: OK). A bare
      *> DATE-COMPILED word, with no period: COBOL7166.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5168B.
       DATE-COMPILED
       PROCEDURE DIVISION.
       P1.
           DISPLAY "D".
           STOP RUN.
