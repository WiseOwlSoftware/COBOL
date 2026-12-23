      *>--- conformance-case
      *> id: pb1531-ec-imp-suffix-turn
      *> rules: [DOC-A.1-99, 2014-DOC-A.1-90, GR-14.6.13.1.6-T13.62,
      *>    2014-GR-14.6.12.1.5-T14.46]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB1531 - the >>TURN form of the EC-IMP-suffix refusal.
      *> §2023:7.3.25.3 SR2: "Exception-name-1 shall be one of the exception
      *> names listed in 14.6.13.1, Exception conditions."
      *>   OK  §2023:7.3.25.3 SR2
      *> §2023:14.6.13.1.1 makes an EC-IMP-suffix name the IMPLEMENTOR's to
      *> define, and this implementation defines none (DOC-A.1-99), so
      *> no exception-name EC-IMP-WIBBLE is listed and the directive is
      *> refused with COBOL0711, positioned at the directive's line.
       >>TURN EC-IMP-WIBBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1531N2.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "HI"
           STOP RUN.
