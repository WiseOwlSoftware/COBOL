      *>--- conformance-case
      *> id: pb7658_repository_intrinsic_2002_names
      *> rules: [2002-FMT-12.2.7.1, 2002-GR-8.3.1.1.5-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7658. The intrinsic format of the function-specifier
      *> (§2002:12.2.7.1) lists intrinsic-function-names, each "a COBOL
      *> word that identifies a specific intrinsic function" from the
      *> §2002:8.11 list (§2002:8.3.1.1.5 -> cite.py OK). ABS, MOD,
      *> REVERSE and UPPER-CASE are on that list, so the specifier is
      *> legal, and §2002:12.2.7.3 GR13 lets each "be specified in a
      *> function-identifier without being preceded by the word
      *> FUNCTION" (cite.py OK). FAILS if a name of the edition's list
      *> is refused, or if a listed name is not then a function.
      *> DERIVATION: ABS(-7) = 7 (§2002:15.6.3 RV1: -(argument-1) when
      *> argument-1 is negative); MOD(11 4) = 11 - 4 * INTEGER(11 / 4)
      *> = 3 (§2002:15.52.3 RV1); REVERSE("abc") = "cba" (§2002:15.65.3
      *> RV1: "the character in position j of the returned value is the
      *> character from position n - j + 1 of argument-1");
      *> UPPER-CASE("abc") = "ABC" (§2002:15.78.3 RV1: "with any
      *> lowercase letters replaced by their corresponding uppercase
      *> letters").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7658D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ABS MOD REVERSE UPPER-CASE INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W               PIC X(3) VALUE "abc".
       01  N               PIC S9 VALUE -7.
       01  R               PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ABS(N) TO R
           DISPLAY "ABS:" R
           MOVE MOD(11 4) TO R
           DISPLAY "MOD:" R
           DISPLAY "REVERSE:" REVERSE(W)
           DISPLAY "UPPER-CASE:" UPPER-CASE(W)
           STOP RUN.
