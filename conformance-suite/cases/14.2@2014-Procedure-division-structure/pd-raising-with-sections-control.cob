      *>--- conformance-case
      *> id: pd-raising-with-sections-control
      *> rules: [SR-14.2.2-8, 2014-SR-14.2.2-8, 2002-SR-14.1.2-8,
      *>    SR-14.2.2-9, 2014-SR-14.2.2-9, 2002-SR-14.1.2-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.2.2 SR8 and SR9: the class and the interface of the
      *> RAISING phrase are specified in the REPOSITORY paragraph. The
      *> procedure division has a section, format 1 of §2023:14.2.1. The
      *> control of the two flagged tests.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRSM.
       PROCEDURE DIVISION.
           DISPLAY "RAISING CLASS-NAME"
           GOBACK.
       END PROGRAM PRSM.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PRSIA.
       END INTERFACE PRSIA.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PRSIB.
       END INTERFACE PRSIB.
       IDENTIFICATION DIVISION.
       CLASS-ID. PRSCA.
       END CLASS PRSCA.
       IDENTIFICATION DIVISION.
       CLASS-ID. PRSCB.
       END CLASS PRSCB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRSS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PRSCA
           INTERFACE PRSIA.
       PROCEDURE DIVISION RAISING PRSCA PRSIA.
       S1 SECTION.
       P1.
           GOBACK.
       END PROGRAM PRSS.
