      *>--- conformance-case
      *> id: figurative_constants_in_string_are_one_character
      *> rules: [GR-8.3.3.6.4-3, 2014-GR-8.3.1.2.5.3-2,
      *>    2002-GR-8.3.1.2.5.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.3.3.6.4 GR3b (§2014:8.3.1.2.5.3 GR2c,
      *> §2002:8.3.1.2.5.3 GR2c): "When a figurative constant is other
      *> than ALL literal-1, the length of the string is one
      *> character." It is so in a STRING statement. Each STRING
      *> transfers one figurative constant and then the literal "Z" to
      *> an item of five characters. The pointer goes from 1 to 3, Z
      *> is the second character, and the first one is the character
      *> of the constant. Fails if the constant fills the receiving
      *> item or has no character.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X5STRF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ONE-LETTER IS "Q"
           SYMBOLIC CHARACTERS SYM-Q IS 1 IN ONE-LETTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S PIC X(5).
       01  P PIC 9(2).
       01  P-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "....." TO S.
           MOVE 1 TO P.
           STRING HIGH-VALUE "Z" DELIMITED BY SIZE
               INTO S WITH POINTER P.
           MOVE P TO P-E.
           DISPLAY "HIGH-VALUE " P-E " " S (2:4).
           IF S (1:1) = HIGH-VALUE
               DISPLAY "ITS CHARACTER"
           ELSE
               DISPLAY "ANOTHER CHARACTER".
           MOVE "....." TO S.
           MOVE 1 TO P.
           STRING LOW-VALUE "Z" DELIMITED BY SIZE
               INTO S WITH POINTER P.
           MOVE P TO P-E.
           DISPLAY "LOW-VALUE " P-E " " S (2:4).
           IF S (1:1) = LOW-VALUE
               DISPLAY "ITS CHARACTER"
           ELSE
               DISPLAY "ANOTHER CHARACTER".
           MOVE "....." TO S.
           MOVE 1 TO P.
           STRING SYM-Q "Z" DELIMITED BY SIZE
               INTO S WITH POINTER P.
           MOVE P TO P-E.
           DISPLAY "SYMBOLIC " P-E " " S.
           STOP RUN.
