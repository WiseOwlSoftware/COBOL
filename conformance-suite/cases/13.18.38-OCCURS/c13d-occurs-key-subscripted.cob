      *>--- conformance-case
      *> id: c13d-occurs-key-subscripted
      *> rules: [SR-13.18.38.3-5, 2014-SR-13.18.38.2-5,
      *>     2002-SR-13.16.36.2-5, SR-13.18.38.3-2,
      *>     2014-SR-13.18.38.2-2, 1985-SR-VI.5.8.3-4]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13d-occurs-key-subscripted-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR2 and SR5: data-name-2 shall be specified
      *> without subscripting (§2002:13.16.36.2 SR5). The key K is
      *> written with a subscript.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D406.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
<<         05 T OCCURS 3 ASCENDING KEY IS K (1).
              10 K PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
