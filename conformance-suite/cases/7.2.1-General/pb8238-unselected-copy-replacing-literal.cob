      *>--- conformance-case
      *> id: pb8238-unselected-copy-replacing-literal
      *> rules: [SR-7.2.1-p2, 2002-SR-7.1-p2, 2014-SR-7.2-p2]
      *> source-format: fixed
      *> files: [PB8238N.cpy]
      *> portable: unverified
      *>---
      *> §2002:7.1 (§2014:7.2; §2023:7.2.1): "The following
      *> elements and the separators required to distinguish
      *> them shall be syntactically correct in the initial
      *> source text and library text", alphanumeric, boolean,
      *> and national literals among them. "Boolean-character-1
      *> shall be a boolean character, '0' or '1', from the
      *> computer's coded character set." (§2023:8.3.3.4.3 SR2;
      *> §2014:8.3.1.2.3.2 SR2; §2002:8.3.1.2.3.2 SR2) A COPY
      *> statement in the false path of an IF directive writes
      *> 2 in a boolean literal of its REPLACING phrase; no
      *> text-word of the library text matches the phrase. It
      *> is the one violation; the control is
      *> pb8238_literals_of_copy_and_replace_statements.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8238I.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF 1 = 2
           COPY PB8238N REPLACING =="Q"== BY ==B"2"==.
       >>END-IF
           DISPLAY "OK".
           STOP RUN.
