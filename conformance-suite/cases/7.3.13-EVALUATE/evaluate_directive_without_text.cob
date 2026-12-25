      *>--- conformance-case
      *> id: evaluate_directive_without_text
      *> rules: [FMT-7.3.13.2, 2014-FMT-7.3.10.1, 2002-FMT-7.2.10.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.3.13.2 (§2014:7.3.10.1): text-1 and text-2 may be left
      *> out, in both formats.
      *> In the first directive the WHEN phrase that is true has no
      *> text; the text of the others is omitted. In the second and the
      *> third only WHEN OTHER applies, and it has no text.
      *> Fails if a phrase without text is refused, or if the text of a
      *> later phrase is taken for its text.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVNOTEXT.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "START"
       >>EVALUATE 2
       >>WHEN 1
           DISPLAY "WRONG 1"
       >>WHEN 2
       >>WHEN 3
           DISPLAY "WRONG 2"
       >>WHEN OTHER
           DISPLAY "WRONG 3"
       >>END-EVALUATE
       >>EVALUATE 4
       >>WHEN 1
           DISPLAY "WRONG 4"
       >>WHEN OTHER
       >>END-EVALUATE
       >>EVALUATE TRUE
       >>WHEN 1 = 2
           DISPLAY "WRONG 5"
       >>WHEN OTHER
       >>END-EVALUATE
       >>EVALUATE TRUE
       >>WHEN 2 = 2
       >>WHEN 3 = 3
           DISPLAY "WRONG 6"
       >>END-EVALUATE
           DISPLAY "END"
           STOP RUN.
