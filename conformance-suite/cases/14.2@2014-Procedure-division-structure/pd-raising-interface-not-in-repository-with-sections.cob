      *>--- conformance-case
      *> id: pd-raising-interface-not-in-repository-with-sections
      *> rules: [SR-14.2.2-9, 2014-SR-14.2.2-9, 2002-SR-14.1.2-9]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pd-raising-with-sections-control
      *> source-format: fixed
      *>---
      *> §2023:14.2.2 SR9: "Interface-name-1 shall be the name of an
      *> interface specified in the REPOSITORY paragraph."
      *> (§2014:14.2.2 and §2002:14.1.2 likewise.) The rule stands for
      *> both formats of the procedure division; here a section follows
      *> the header, format 1. The REPOSITORY paragraph does not specify
      *> the interface
      *> PRIIB. A compiler that checks the phrase only where
      *> paragraphs follow the header accepts the marked line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRIM.
       PROCEDURE DIVISION.
           DISPLAY "RAISING CLASS-NAME"
           GOBACK.
       END PROGRAM PRIM.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PRIIA.
       END INTERFACE PRIIA.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PRIIB.
       END INTERFACE PRIIB.
       IDENTIFICATION DIVISION.
       CLASS-ID. PRICA.
       END CLASS PRICA.
       IDENTIFICATION DIVISION.
       CLASS-ID. PRICB.
       END CLASS PRICB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRIS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PRICA
           INTERFACE PRIIA.
<<     PROCEDURE DIVISION RAISING PRICA PRIIB.
       S1 SECTION.
       P1.
           GOBACK.
       END PROGRAM PRIS.
