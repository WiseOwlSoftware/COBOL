      *>--- conformance-case
      *> id: turn_directives_well_formed
      *> rules: [SR-7.3.25.3-2, 2014-SR-7.3.20.2-2, 2002-SR-7.2.19.2-2,
      *>    SR-7.3.25.3-3, 2002-SR-7.2.19.2-3, 2014-SR-7.3.20.2-3,
      *>    SR-7.3.3-3, SR-7.3.3-6, SR-7.3.25.3-1, 2014-SR-7.3.2-3,
      *>    2002-SR-7.2.2-3, 2014-SR-7.3.2-6, 2002-SR-7.2.2-6,
      *>    2014-SR-7.3.20.2-1, 2002-SR-7.2.19.2-1, FMT-7.3.25.2]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:7.3.25.3 SR2 and SR3 (§2014:7.3.20.2, §2002:7.2.19.2):
      *> the names are exception-names of the standard, none twice.
      *> The control of 4 flagged tests.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TURNOK.
       PROCEDURE DIVISION.
       MAIN-P.
       >>TURN EC-SIZE EC-BOUND CHECKING ON
       >>TURN EC-ALL CHECKING OFF
           DISPLAY "DONE"
           STOP RUN.
