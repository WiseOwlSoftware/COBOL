      *>--- conformance-case
      *> id: implements-by-value-vs-prototype-by-reference
      *> rules: [GR-9.3.8.2.3-1, SR-11.8.3-2, 2014-SR-11.8.2-2,
      *>    2014-GR-9.3.8.1.2-1, 2002-SR-11.7.2-2, 2002-GR-9.3.7.1.2-1]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "the violation stands in the source text of the paragraph"}
      *> control: implements-by-value-vs-prototype-by-reference-control
      *> source-format: fixed
      *>---
      *> §2023:9.3.8.2.3 GR1 (§2014:9.3.8.1.2 GR1): "The number of
      *> parameters are the same, with consistent BY REFERENCE and BY
      *> VALUE specifications". §2002:9.3.7.1.2 GR1 asks for the same
      *> "consistent BY REFERENCE and BY VALUE specifications" of the
      *> method in the implementing interface. The prototype of the
      *> interface has its parameter BY REFERENCE, the method that
      *> implements it BY VALUE. The other way round is
      *> pb1051-implements-by-reference-vs-prototype-by-value.
      *> Fails if only a parameter BY VALUE of the interface is
      *> compared.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IBRV1.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01  A PIC S9(4).
       PROCEDURE DIVISION USING BY REFERENCE A.
       END METHOD M.
       END INTERFACE IBRV1.
       IDENTIFICATION DIVISION.
       CLASS-ID. CBRV1 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IBRV1.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IBRV1.
       PROCEDURE DIVISION.
<<     METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01  A PIC S9(4).
       PROCEDURE DIVISION USING BY VALUE A.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS CBRV1.
