      *>--- conformance-case
      *> id: pb8236-unselected-if-not-equal-sign-at-2002
      *> rules: [SR-7.2.1-p2, 2002-SR-7.1-p2, 2014-SR-7.2-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.1 (§2002:7.1; §2014:7.2): "The following elements
      *> and the separators required to distinguish them shall be
      *> syntactically correct in the initial source text and library
      *> text", compiler directives among them. The relational
      *> operators of 2002 end at <= (§2002:8.7.5.1); <> is one from
      *> 2014 (§2014:8.7.5.1), so at 2002 the condition is no
      *> relation condition. The IF directive stands in a WHEN phrase
      *> that is not selected. It is the one violation; the control
      *> is pb8236_unselected_operands_of_each_edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8236C.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>EVALUATE 1
       >>WHEN 2
       >>IF 1 <> 2
       >>END-IF
       >>END-EVALUATE
           DISPLAY "OK".
           STOP RUN.
