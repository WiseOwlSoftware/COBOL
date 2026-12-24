      *>--- conformance-case
      *> id: pb8019_source_format_optional_words_left_out
      *> rules: [FMT-7.3.24.2, 2002-FMT-7.2.18.1,
      *>    2014-FMT-7.3.19.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The format is SOURCE FORMAT IS { FIXED | FREE }
      *> (§2023:7.3.24.2; §2014:7.3.19.1; §2002:7.2.18.1); FORMAT and
      *> IS are optional words (§2023:5.2.3; §2014:5.2.3; §2002:5.2.3),
      *> and each may be left out without the other. SOURCE IS FREE
      *> reads the lines after it in free form, SOURCE FORMAT FIXED in
      *> fixed form (the comment is one by its indicator area), SOURCE
      *> FREE in free form, and SOURCE FORMAT IS FIXED in fixed form.
      *> Fails if a form of the directive is refused, or does not
      *> switch the form of the lines after it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8019G.
       PROCEDURE DIVISION.
       MAIN-P.
       >>SOURCE IS FREE
DISPLAY "IS FREE"
       >>SOURCE FORMAT FIXED
000100* A COMMENT LINE OF FIXED FORM
000200     DISPLAY "FORMAT FIXED"
       >>SOURCE FREE
DISPLAY "FREE"
       >>SOURCE FORMAT IS FIXED
000300     DISPLAY "FORMAT IS FIXED"
000400     STOP RUN.
