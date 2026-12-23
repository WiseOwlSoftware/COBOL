      *>--- conformance-case
      *> id: pb8237-unselected-if-order-of-alphanumeric
      *> rules: [SR-7.2.1-p2, 2002-SR-7.1-p2, 2014-SR-7.2-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.1 (§2002:7.1; §2014:7.2): "The following elements
      *> and the separators required to distinguish them shall be
      *> syntactically correct in the initial source text and library
      *> text", compiler directives among them. Operands that are not
      *> numeric are compared with an equality operator alone
      *> (§2023:7.3.8.2 SR1a.2; §2014:7.3.7.1 SR1a.2; §2002:7.2.7.1
      *> SR1a.2). The IF directive stands in the false path of
      *> another; ZZ could be of no category that > admits beside
      *> "A". It is the one violation; the control is
      *> pb8237_unselected_operands_well_formed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8237G.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF 1 = 2
       >>IF ZZ > "A"
       >>END-IF
       >>END-IF
           DISPLAY "OK".
           STOP RUN.
