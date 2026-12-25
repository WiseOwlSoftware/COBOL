*>--- conformance-case
*> id: pb770-alphabet-national-duplicate
*> rules: [SR-12.3.7.3-14, 2014-SR-12.3.6.2-14, 2002-SR-12.2.6.2-14]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: suite14_alphabet_national_literal_phrases
*> source-format: free
*>---
*> §2023:12.3.7.3 SR14 a: "A given character shall not be specified more than once in that ALPHABET clause." The
*> sentence stands above the parts for the two classes, in §2014:12.3.6.2 and §2002:12.2.6.2 too, so it binds a
*> national alphabet as well: N"B" is written after ALSO and again as the next operand.
*> Fails if only the characters of an alphanumeric alphabet are compared.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB770ALPHABETNATIONA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NDUP FOR NATIONAL IS N"A" ALSO N"B", N"B". *> <<
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FILLER PIC X.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE".
           STOP RUN.
