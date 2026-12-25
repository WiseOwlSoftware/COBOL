      *>--- conformance-case
      *> id: if_directive_without_text
      *> rules: [FMT-7.3.16.2, 2014-FMT-7.3.14.1, 2002-FMT-7.2.13.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.3.16.2 (§2014:7.3.14.1, §2002:7.2.13.1): text-1, text-2
      *> and the ELSE phrase may each be left out.
      *> In the first directive text-1 is left out and the condition is
      *> false, in the second it is left out and the condition is true.
      *> In the third text-2 is left out and the condition is false, in
      *> the fourth true. The last two have no ELSE phrase, one with
      *> text-1 and one without.
      *> Fails if a phrase without text is refused, or if the text of the
      *> other phrase is taken for its text.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFNOTEXT.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "START"
       >>IF 1 = 2
       >>ELSE
           DISPLAY "TWO"
       >>END-IF
       >>IF 1 = 1
       >>ELSE
           DISPLAY "WRONG 1"
       >>END-IF
       >>IF 1 = 2
           DISPLAY "WRONG 2"
       >>ELSE
       >>END-IF
       >>IF 1 = 1
           DISPLAY "FOUR"
       >>ELSE
       >>END-IF
       >>IF 1 = 1
           DISPLAY "FIVE"
       >>END-IF
       >>IF 1 = 1
       >>END-IF
           DISPLAY "END"
           STOP RUN.
