      *>--- conformance-case
      *> id: numeric_literal_as_partial_word
      *> rules: [SR-7.2.3.3-13, 2014-SR-7.2.2.2-15, 2002-SR-7.1.2.2-16,
      *>    SR-7.2.4.3-7, 2014-SR-7.2.3.2-7, 2002-SR-7.1.3.2-7]
      *> accept: {from: 2002}
      *> files: [NUMPART.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.3 SR13 (§2014:7.2.2.2 SR15, §2002:7.1.2.2 SR16) and
      *> §2023:7.2.4.3 SR7 (§2014:7.2.3.2 SR7, §2002:7.1.3.2 SR7): "An
      *> alphanumeric, boolean, or national literal shall not be
      *> specified as partial-word-1 or partial-word-2." A numeric
      *> literal is none of the three and is one text-word, so 01 to 04
      *> are allowed, in COPY and in REPLACE.
      *> COPY makes V-02 of the V-01 of the library text, REPLACE makes
      *> V-04 of the V-03 behind it.
      *> Fails if every literal is refused as a partial word, or if one
      *> of the two is not replaced (a, c).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMPARTP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V-01 PIC X VALUE "a".
       01 V-02 PIC X VALUE "b".
       01 V-03 PIC X VALUE "c".
       01 V-04 PIC X VALUE "d".
       PROCEDURE DIVISION.
       MAIN-P.
           COPY NUMPART REPLACING TRAILING ==01== BY ==02==.
           REPLACE TRAILING ==03== BY ==04==.
           DISPLAY V-03.
           STOP RUN.
