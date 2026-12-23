      *>--- conformance-case
      *> id: pb8235-unselected-flag-02-at-2002
      *> rules: [SR-7.2.1-p2, 2002-SR-7.1-p2, 2014-SR-7.2-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.1 (§2002:7.1; §2014:7.2): "The following elements
      *> and the separators required to distinguish them shall be
      *> syntactically correct in the initial source text and library
      *> text", compiler directives and floating indicators among
      *> them. FLAG-02 is a compiler-directive word from 2014
      *> (§2014:8.12; §2023:8.12); §2002:8.12 does not list it, so
      *> there the line is no compiler directive. FLAG-02 stands in
      *> the text of an ELSE phrase that is left out. It is the one
      *> violation; the control is
      *> pb8235_unselected_text_is_not_read.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8235J.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF 1 = 1
       >>ELSE
       >>FLAG-02 ALL ON
       >>END-IF
           DISPLAY "OK".
           STOP RUN.
