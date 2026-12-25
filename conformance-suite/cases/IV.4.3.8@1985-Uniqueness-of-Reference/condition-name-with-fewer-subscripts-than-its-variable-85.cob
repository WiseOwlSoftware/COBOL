      *>--- conformance-case
      *> id: condition-name-with-fewer-subscripts-than-its-variable-85
      *> rules: [1985-SR-IV.4.3.8.6-p3, 1985-SR-IV.4.3.8.6-p4]
      *> flag: {kind: syntax, at: [85]}
      *> control:
      *>    condition-name-with-fewer-subscripts-than-its-variable-85-control
      *> source-format: fixed
      *>---
      *> §1985:IV.4.3.8.6: "If references to a conditional variable
      *> require subscripting, reference to any of its condition-names
      *> also requires the same combination of subscripting." V is an
      *> item of a table of two dimensions and needs two subscripts;
      *> the reference to V-ON has one. "The format and restrictions on
      *> the combined use of qualification and subscripting of
      *> condition-names is exactly that of 'identifier'".
      *> A compiler that asks for a subscript and does not count them
      *> fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNSUBN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  R OCCURS 2 TIMES.
               10  V PIC X OCCURS 3 TIMES.
                   88  V-ON VALUE "Y".
       PROCEDURE DIVISION.
       P1.
           MOVE ALL "N" TO G.
           MOVE "Y" TO V (2, 3).
<<         IF V-ON OF R (2)
               DISPLAY "ON"
           ELSE
               DISPLAY "OFF".
           STOP RUN.
