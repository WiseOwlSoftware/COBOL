      *>--- conformance-case
      *> id: function_name_as_a_text_name
      *> rules: [2002-SR-8.3.1.1-5, 2014-SR-8.3.1.1-5, SR-8.3.2.1-5]
      *> accept: {from: 2002}
      *> files: [MAX.cpy]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1 SR5 (§2014:8.3.1.1 SR5, §2023:8.3.2.1 SR5):
      *> "Intrinsic-function-names may be used as user-defined words and
      *> system-names". A text-name is a system-name (§2002:8.3.1.1.2).
      *> MAX, the name of a function, is the text-name of the COPY
      *> statement and the data-name the library text declares, and it
      *> is still the function's name.
      *> Fails if one of the three uses is refused, or taken for
      *> another.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNTEXT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY MAX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY MAX.
           IF FUNCTION MAX (3 7 5) = 7 DISPLAY "SEVEN".
           STOP RUN.
