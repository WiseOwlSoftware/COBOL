      *>--- conformance-case
      *> id: cce_boolean_condition_of_length_one
      *> rules: [2002-SR-7.2.7.1-1, 2014-SR-7.3.7.1-1, SR-7.3.8.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2cce08_boolean_condition_length_refused: the
      *> boolean literal has one boolean character, as §2002:7.2.7.1
      *> SR1b asks, and the condition is true.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CCE08C.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>IF B"1"
           DISPLAY "TAKEN"
       >>END-IF
           DISPLAY "END"
           STOP RUN.
