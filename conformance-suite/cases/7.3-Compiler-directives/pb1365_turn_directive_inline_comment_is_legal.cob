*>--- conformance-case
*> id: pb1365_turn_directive_inline_comment_is_legal
*> rules: [SR-7.3.3-3, 2014-SR-7.3.2-4, 2014-SR-6.4.3.2-p1, SR-7.3.3-4,
*>    SR-6.4.4.3-p1]
*> accept: {from: 2014}
*> source-format: free
*>---
      *> PB1365 - ISO 7.3.3 SR3: a directive may be followed by an optional
      *>   inline comment; only OTHER words after CHECKING ON|OFF [WITH
      *>   LOCATION] are refused (the negative pb1365-turn-directive-trailing-
      *>   word). This is the control: the same directive with a trailing
      *>   inline comment compiles and runs.
      *> cite.py --check 7.3.3 "may be followed only by space characters
      *>   and an optional inline comment" -> OK  7.3.3 3)
       >>TURN EC-ALL CHECKING OFF *> nothing else follows the phrase
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1365P.
       PROCEDURE DIVISION.
           DISPLAY "TURN-OK"
           STOP RUN.
