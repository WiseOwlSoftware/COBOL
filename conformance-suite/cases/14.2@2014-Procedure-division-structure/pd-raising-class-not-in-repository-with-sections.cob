      *>--- conformance-case
      *> id: pd-raising-class-not-in-repository-with-sections
      *> rules: [SR-14.2.2-8, 2014-SR-14.2.2-8, 2002-SR-14.1.2-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pd-raising-with-sections-control
      *> source-format: fixed
      *>---
      *> §2023:14.2.2 SR8: "Object-class-name-1 shall be the name of a
      *> class specified in the REPOSITORY paragraph."
      *> (§2014:14.2.2 and §2002:14.1.2 likewise.) The rule stands for
      *> both formats of the procedure division; here a section follows
      *> the header, format 1. The REPOSITORY paragraph does not specify
      *> the class
      *> PRCCB. A compiler that checks the phrase only where
      *> paragraphs follow the header accepts the marked line, and so
      *> does one that looks up only the first class after RAISING.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRCM.
       PROCEDURE DIVISION.
           DISPLAY "RAISING CLASS-NAME"
           GOBACK.
       END PROGRAM PRCM.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PRCIA.
       END INTERFACE PRCIA.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PRCIB.
       END INTERFACE PRCIB.
       IDENTIFICATION DIVISION.
       CLASS-ID. PRCCA.
       END CLASS PRCCA.
       IDENTIFICATION DIVISION.
       CLASS-ID. PRCCB.
       END CLASS PRCCB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRCS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PRCCA
           INTERFACE PRCIA.
<<     PROCEDURE DIVISION RAISING PRCCA PRCCB PRCIA.
       S1 SECTION.
       P1.
           GOBACK.
       END PROGRAM PRCS.
