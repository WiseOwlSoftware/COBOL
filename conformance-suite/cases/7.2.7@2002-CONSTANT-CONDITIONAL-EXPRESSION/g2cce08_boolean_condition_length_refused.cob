      *>--- conformance-case
      *> id: g2cce08_boolean_condition_length_refused
      *> rules: [2002-SR-7.2.7.1-1, 2014-SR-7.3.7.1-1, SR-7.3.8.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: cce_boolean_condition_of_length_one
      *> source-format: fixed
      *>---
      *> §2002:7.2.7.1 SR1b (§2014:7.3.7.1, §2023:7.3.8.2): "A boolean
      *> condition as specified in 8.8.4.1.2, Boolean condition", whose
      *> expression "shall reference only boolean items of length 1"
      *> (§2002:8.8.4.1.2.2 SR1). The literal of the marked line has
      *> two boolean characters.
      *> Fails if the marked line is accepted in silence, as by a
      *> compiler that takes a literal with any bit set as true.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CCE08.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<     >>IF B"11"
           DISPLAY "TAKEN"
       >>END-IF
           DISPLAY "END"
           STOP RUN.
