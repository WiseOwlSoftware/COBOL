      *>--- conformance-case
      *> id: pb7658_repository_intrinsic_2014_name
      *> rules: [FMT-12.3.8.2, 2014-GR-8.3.1.1.5-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7658. The intrinsic format of the function-specifier
      *> (§2023:12.3.8.2) lists intrinsic-function-names, each "a COBOL
      *> word that identifies a specific intrinsic function. The list of
      *> intrinsic function names is given in 8.11" (§2014:8.3.1.1.5,
      *> §2023:8.3.2.6 -> cite.py OK). TRIM is on the 2014 and 2023
      *> lists (§2014:15.89, §2023:15.96), so the list below is legal
      *> from COBOL-2014; at COBOL-2002 TRIM is no function and the same
      *> list is refused (12.2.7@2002-REPOSITORY-PARAGRAPH/
      *> pb7658-repository-intrinsic-name-of-later-edition). FAILS if
      *> the compiler refuses TRIM here, or if TRIM is then not a
      *> function referenced without the word FUNCTION.
      *> DERIVATION: §2014:15.89.3 RV3 - "If neither LEADING nor
      *> TRAILING is specified, the returned value is a character string
      *> that consists of the characters in argument-1 beginning from
      *> the leftmost character position that does not contain a space
      *> character through the rightmost character position that does
      *> not contain a space character" (cite.py OK): "  ab  " -> "ab".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7658B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION UPPER-CASE TRIM INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W               PIC X(6) VALUE "  ab  ".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "[" TRIM(W) "]"
           DISPLAY "[" UPPER-CASE(TRIM(W)) "]"
           STOP RUN.
