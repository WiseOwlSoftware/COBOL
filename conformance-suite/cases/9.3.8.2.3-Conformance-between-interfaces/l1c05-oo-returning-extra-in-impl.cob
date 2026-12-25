      *>--- conformance-case
      *> id: l1c05-oo-returning-extra-in-impl
      *> rules: [GR-9.3.8.2.3-4, 2014-GR-9.3.8.1.2-4,
      *>    2002-GR-9.3.7.1.2-4]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The numbered items
      *>    say what every method of the implementing interface shall
      *>    satisfy, a requirement on the source text"}
      *> control: l1c05-oo-returning-extra-in-impl-control
      *> source-format: fixed
      *>---
      *> §2002:9.3.7.1.2 GR4: "The presence or absence of the procedure
      *> division RETURNING phrase is the same in the corresponding
      *> methods." The method of the class, on whose paragraph the mark
      *> stands, has a RETURNING phrase and the one of the interface has
      *> none. The control has it in neither.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C05QI.
       PROCEDURE DIVISION.
       METHOD-ID. ADDV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-V PIC 9(4).
       01 LK-R PIC 9(4).
       PROCEDURE DIVISION USING LK-V.
       END METHOD ADDV.
       END INTERFACE L1C05QI.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C05QC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE L1C05QI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS L1C05QI.
       PROCEDURE DIVISION.
<<     METHOD-ID. ADDV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-V PIC 9(4).
       01 LK-R PIC 9(4).
       PROCEDURE DIVISION USING LK-V RETURNING LK-R.
       MAIN.
           CONTINUE.
       END METHOD ADDV.
       END OBJECT.
       END CLASS L1C05QC.
