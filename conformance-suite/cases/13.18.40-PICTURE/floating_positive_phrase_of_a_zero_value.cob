      *>--- conformance-case
      *> id: floating_positive_phrase_of_a_zero_value
      *> rules: [GR-13.18.40.5-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.5 rule 6 and Table 9: the character-1 of the
      *> POSITIVE phrase, used as a floating insertion symbol, gives
      *> literal-3 for "Data item positive or zero" and spaces for a
      *> negative one. In MMM9 the 9 is "the first character
      *> position for which no floating insertion editing is
      *> specified", so 0 is shown as a digit with the literal
      *> immediately before it: rule 6 a).
      *> Fails if the literal is inserted only for a value greater
      *> than zero: spaces and 0.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EDPOSZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC MMM9
              EDITING M FOR POSITIVE IS "+".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 0 TO E
           DISPLAY "[" E "]"
           MOVE 5 TO E
           DISPLAY "[" E "]"
           MOVE -5 TO E
           DISPLAY "[" E "]"
           STOP RUN.
