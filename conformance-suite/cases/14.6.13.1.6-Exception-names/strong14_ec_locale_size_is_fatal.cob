      *>--- conformance-case
      *> id: strong14_ec_locale_size_is_fatal
      *> rules: [GR-14.6.13.1.6-T13.69, 2014-GR-14.6.12.1.5-T14.53,
      *>    2002-GR-14.5.12.1.5-T14.43, 2002-GR-13.16.38.4-14,
      *>    2014-GR-13.18.40.4-14, GR-13.18.40.5-14]
      *> accept: {from: 2002}
      *> requires: [A.3-44, A.3-46, A.4.9]
      *> termination: error
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.1.6, Table 13: "EC-LOCALE-SIZE | Fatal | Digits
      *> were truncated in locale editing". A has 20 positions, which
      *> hold the edited number with the separators of any locale. B
      *> has 5 positions, fewer than the digits of 123456, so digits
      *> are truncated in every locale. The procedure completes
      *> normally and the run unit ends there because the condition is
      *> fatal: were it nonfatal, AFTER THE MOVE would print.
       >>TURN EC-LOCALE-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14LSZ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC Z(6)9 LOCALE IS L1 SIZE IS 20.
       01 B PIC Z(6)9 LOCALE IS L1 SIZE IS 5.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE-SIZE.
       D-1-P.
           DISPLAY FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE 123456 TO A
           DISPLAY "20 POSITIONS"
           MOVE 123456 TO B
           DISPLAY "AFTER THE MOVE"
           STOP RUN.
