      *>--- conformance-case
      *> id: pb7690_prototype_signature_same
      *> rules: [SR-10.6.2-2, GR-10.2-p1, GR-10.3-p1, 2014-SR-10.6.2-2,
      *>    FMT-10.6.1, SR-10.6.2-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB7690. ISO/IEC 1989:2023 10.6.2 SR2: a prototype and
      *> its definition in one group have the same signature. These two
      *> agree in every member 8.13 lists: the formal, the DECIMAL-POINT
      *> IS COMMA clause, the currency symbol and its string, and the
      *> exceptions of the RAISING phrase, which the definition names in
      *> the other order (a list of exceptions has no order). So the
      *> group translates, and the CALL reaches the definition, which
      *> displays its argument.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7690S IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "U"
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X.
       PROCEDURE DIVISION USING A RAISING EC-USER-ONE EC-USER-TWO.
       END PROGRAM PB7690S.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7690M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB7690S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "K".
       PROCEDURE DIVISION.
       P1.
           CALL PB7690S USING W
           STOP RUN.
       END PROGRAM PB7690M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7690S.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "U"
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X.
       PROCEDURE DIVISION USING A RAISING EC-USER-TWO EC-USER-ONE.
       P1.
           DISPLAY "GOT " A.
           EXIT PROGRAM.
       END PROGRAM PB7690S.
