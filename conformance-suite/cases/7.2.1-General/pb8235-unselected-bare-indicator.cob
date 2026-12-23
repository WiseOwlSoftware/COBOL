      *>--- conformance-case
      *> id: pb8235-unselected-bare-indicator
      *> rules: [SR-7.2.1-p2, 2002-SR-7.1-p2, 2014-SR-7.2-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.1 (§2002:7.1; §2014:7.2): "The following elements
      *> and the separators required to distinguish them shall be
      *> syntactically correct in the initial source text and library
      *> text", compiler directives and floating indicators among
      *> them. A compiler directive is the compiler directive
      *> indicator "followed by compiler-instruction" (§2023:7.3.3
      *> SR5; §2014:7.3.2 SR5; §2002:7.2.2 SR5). The indicator
      *> introduces nothing in the false path of the IF directive. It
      *> is the one violation; the control is
      *> pb8235_unselected_text_is_not_read.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8235H.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF 1 = 2
       >>
       >>END-IF
           DISPLAY "OK".
           STOP RUN.
