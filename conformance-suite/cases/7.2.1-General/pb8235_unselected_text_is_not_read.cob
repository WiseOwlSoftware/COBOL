      *>--- conformance-case
      *> id: pb8235_unselected_text_is_not_read
      *> rules: [SR-7.2.1-p2, 2002-SR-7.1-p2, 2014-SR-7.2-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The control of the pb8235 refusals. "Other indicators,
      *> language elements, and separators need not be syntactically
      *> correct until the completion of the text manipulation stage"
      *> (§2023:7.2.1; §2014:7.2; §2002:7.1): the lines a
      *> conditional-compilation directive leaves out hold words that
      *> make no statement, a >> that begins no line, and correctly
      *> written directives that every edition from 2002 has. None of
      *> them acts, and the program displays the line of each
      *> selected branch.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8235C1.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF 1 = 2
       >>PAGE
       >>LISTING OFF
           TOTAL NONSENSE HERE > > AND >>WIBBLE
       >>IF 1 = 1
       >>DEFINE VV AS 1
       >>END-IF
       >>ELSE
           DISPLAY "ELSE".
       >>END-IF
       >>EVALUATE 1
       >>WHEN 2
       >>PROPAGATE ON
           MORE NONSENSE
       >>WHEN 1
           DISPLAY "WHEN".
       >>END-EVALUATE
       >>IF VV IS DEFINED
           DISPLAY "VV".
       >>END-IF
           DISPLAY "OK".
           STOP RUN.
