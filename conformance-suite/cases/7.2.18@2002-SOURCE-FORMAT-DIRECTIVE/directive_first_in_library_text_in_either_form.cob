      *>--- conformance-case
      *> id: directive_first_in_library_text_in_either_form
      *> rules: [2002-GR-7.2.18.2-4, 2002-GR-6-p1, GR-7.3.24.3-4,
      *>    2014-GR-7.3.19.2-4, GR-6.1-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> files: [SFFREE.cpy, SFFIXED.cpy]
      *>---
      *> §2002:7.2.18.2 GR4: a SOURCE FORMAT directive that is the
      *> first line of library text "may be in either fixed form or
      *> free form", whatever the form of the program that copies
      *> it. This program is in fixed form. SFFREE begins with the
      *> directive in column 1, in free form, and goes on in free
      *> form; SFFIXED begins with it in the program-text area, in
      *> fixed form, and goes on in fixed form, with a sequence
      *> area. After each the program is in fixed form again (GR5).
      *> Fails if the directive in column 1 is taken for a sequence
      *> number, or the text after it for fixed form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SFLIB.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "BEFORE"
           COPY SFFREE.
           DISPLAY "BETWEEN"
           COPY SFFIXED.
           DISPLAY "AFTER"
           STOP RUN.
