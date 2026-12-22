      *>--- conformance-case
      *> id: 2014-SR-7_2_2_2-11-3
      *> rules: [2014-SR-7.2.2.2-11]
      *> files: [w65536-lib.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.2.2.2 SR11: a text-word of 65,536 characters in library
      *> text is refused (COBOL2572, reported in the library text).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY w65536-lib.
       PROCEDURE DIVISION.
           DISPLAY FUNCTION LENGTH(WL)
           DISPLAY WL(65500:10)
           STOP RUN.
