      *>--- conformance-case
      *> id: pb7920-set-locale-alphanumeric-function
      *> rules: [SR-14.9.39.3-27, 2002-SR-14.8.35.2-26]
      *> source-format: fixed
      *>---
      *> The refusal beside pb7920-set-locale-pointer-function. ISO
      *> §2023:14.9.39.3 SR27: "Identifier-10 shall reference a data
      *> item of category data-pointer." FUNCTION UPPER-CASE
      *> references an alphanumeric one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7920SR.
       PROCEDURE DIVISION.
           SET LOCALE LC_ALL TO FUNCTION UPPER-CASE("en")
           STOP RUN.
