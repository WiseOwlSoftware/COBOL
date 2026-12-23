      *>--- conformance-case
      *> id: pb8235-unselected-flag-85-at-2023
      *> rules: [SR-7.2.1-p2, 2002-SR-7.1-p2, 2014-SR-7.2-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.1 (§2002:7.1; §2014:7.2): "The following elements
      *> and the separators required to distinguish them shall be
      *> syntactically correct in the initial source text and library
      *> text", compiler directives and floating indicators among
      *> them. FLAG-85 is a compiler-directive word of 2002 and 2014
      *> (§2002:8.12; §2014:8.12); §2023:8.12 does not list it, so
      *> there the line is no compiler directive. FLAG-85 stands in
      *> the false path of the IF directive. It is the one violation;
      *> the control is pb8235_unselected_text_is_not_read.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8235K.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF 1 = 2
       >>FLAG-85 ALL ON
       >>END-IF
           DISPLAY "OK".
           STOP RUN.
