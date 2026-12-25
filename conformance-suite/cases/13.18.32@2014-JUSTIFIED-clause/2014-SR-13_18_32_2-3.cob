      *>--- conformance-case
      *> id: 2014-SR-13_18_32_2-3
      *> rules: [2002-SR-13.16.30.2-3, 2014-SR-13.18.32.2-3,
      *>    SR-13.18.32.3-3, 1985-SR-VI.5.6.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: 2014-SR-13_18_32_2-3-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.32.3 SR3 (§2014:13.18.32.2 SR3, §2002:13.16.30.2
      *> SR3): "The JUSTIFIED clause may be specified only for a data
      *> item whose category is alphabetic, alphanumeric, boolean, or
      *> national." At 85 it cannot be specified for an item "for which
      *> editing is specified" (§1985:VI.5.6.3 SR3).
      *> X is of class alphanumeric and category alphanumeric-edited. A
      *> compiler that checks the class accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. J3ANEDI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  X PIC XXBXX JUSTIFIED.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
