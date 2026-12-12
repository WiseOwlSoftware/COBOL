      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VI_3_2_1_1
      *> rules: [1985-FMT-VI.3.2.1.1]
      *> accept: [85]
      *>---
      *> §1985:VI.3.2.1.1 (Structure). An output test: the program must
      *> translate and run at 85 and DISPLAY exactly the lines its .out
      *> holds, the outcome the rule requires. Placed from the audit's
      *> draft, confirmed by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDTEST.
       AUTHOR. A TESTER.
       INSTALLATION. AUDIT LAB.
       DATE-WRITTEN. JANUARY 1 1990.
       SECURITY. NONE.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "IDENTIFICATION OK".
           EXIT PROGRAM.
       END PROGRAM IDTEST.
      *>--- test
      *> id: pb5168-comment-entry-header-without-period
      *> rules: [1985-FMT-VI.3.2.1.1, 1985-FMT-IV.6.1.3.1]
      *> portable: unverified
      *>---
      *> kb/Work PB5168 - §1985:III "Paragraph Header. A reserved word,
      *> followed by the separator period" and §1985:IV.2.1.6 "The
      *> separator period, when used in the formats, has the status of a
      *> required word" (cite.py --check: OK). The format prints
      *> `AUTHOR.`; this AUTHOR has no period after it: COBOL7166.
      *> Before, the logical conversion wrote the header's periods
      *> itself, so the program compiled and ran.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5168A.
       AUTHOR JOHN SMITH.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "D".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VI_3_2_1_2-1
      *> rules: [1985-SR-VI.3.2.1.2-1]
      *> accept: [85]
      *>---
      *> §1985:VI.3.2.1.2 SR1 (Structure). An output test: the program
      *> must translate and run at 85 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CMTENT.
000300 AUTHOR. ANY CHARS: "UNBALANCED (PAREN = + * / $ , ; .
000400     SECOND LINE OF THE SAME COMMENT-ENTRY, NO HYPHEN NEEDED.
000500 ENVIRONMENT DIVISION.
000600 DATA DIVISION.
000700 PROCEDURE DIVISION.
000800 P1.
000900     DISPLAY "OK".
001000     EXIT PROGRAM.
       END PROGRAM CMTENT.
      *>--- test
      *> id: pb5169-comment-entry-hyphen-continuation
      *> rules: [1985-SR-VI.3.2.1.2-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5169 - §1985:VI.3.2.1.2 SR1: "The continuation of the
      *> comment-entry by the use of the hyphen in the indicator area is
      *> not permitted; however, the comment-entry may be contained on
      *> one or more lines." (cite.py --check: OK). The AUTHOR entry's
      *> second line has a hyphen in the indicator area: COBOL7165.
      *> Before, the entry was discarded with the commentary and the
      *> program compiled with no diagnostic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5169A.
       AUTHOR. A LONG NAME THAT IS BROKEN IN THE MIDDLE OF A WO
      -    RD AND CONTINUED WITH A HYPHEN.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "OK".
           STOP RUN.
