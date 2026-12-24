      *>--- conformance-case
      *> id: hexadecimal_national_literal_of_the_letter_g
      *> rules: [2002-SR-8.3.1.2.4.2-4]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.2.4.2 SR4: "Hex-character-sequence-1 shall be
      *> composed of hexadecimal digits". G is none, so the literal
      *> is illegal however many digits make a national character
      *> (SR5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NXLETG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC N(4) VALUE NX"GGGGGGGG".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "ACCEPTED"
           STOP RUN.
