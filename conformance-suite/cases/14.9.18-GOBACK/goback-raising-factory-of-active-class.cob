      *>--- conformance-case
      *> id: goback-raising-factory-of-active-class
      *> rules: [SR-14.9.18.3-4]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: strong14-goback-object-legal
      *> source-format: fixed
      *>---
      *> §2023:14.9.18.3 SR4c: for an item with the ACTIVE-CLASS phrase,
      *> "the presence or absence of the FACTORY phrase shall be the
      *> same as that specified in the RAISING phrase of the procedure
      *> division header". The item A is FACTORY OF ACTIVE-CLASS and the
      *> header names the class K6GCA without FACTORY.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. K6GOM.
       PROCEDURE DIVISION.
           DISPLAY "GOBACK RAISING OBJECT"
           GOBACK.
       END PROGRAM K6GOM.
       IDENTIFICATION DIVISION.
       CLASS-ID. K6GCA.
       END CLASS K6GCA.
       IDENTIFICATION DIVISION.
       CLASS-ID. K6GCF.
       END CLASS K6GCF.
       IDENTIFICATION DIVISION.
       CLASS-ID. K6GCC.
       END CLASS K6GCC.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. K6GIA.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE K6GIA.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. K6GIX.
       END INTERFACE K6GIX.
       IDENTIFICATION DIVISION.
       CLASS-ID. K6GCB INHERITS FROM K6GCA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS K6GCA
           CLASS K6GCC.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
<<     PROCEDURE DIVISION RAISING K6GCA. GOBACK RAISING A.
       END METHOD M.
       END OBJECT.
       END CLASS K6GCB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. K6GOS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS K6GCA
           CLASS K6GCB
           CLASS K6GCC
           CLASS K6GCF
           INTERFACE K6GIA
           INTERFACE K6GIX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XSUB USAGE OBJECT REFERENCE K6GCB.
       01 XOTHER USAGE OBJECT REFERENCE K6GCC.
       01 XFCA USAGE OBJECT REFERENCE FACTORY OF K6GCA.
       01 XCF USAGE OBJECT REFERENCE K6GCF.
       01 XFCF USAGE OBJECT REFERENCE FACTORY OF K6GCF.
       01 XIA USAGE OBJECT REFERENCE K6GIA.
       01 XIX USAGE OBJECT REFERENCE K6GIX.
       01 XU USAGE OBJECT REFERENCE.
       01 XN PIC X(4).
       PROCEDURE DIVISION RAISING K6GCA FACTORY OF K6GCF K6GIA.
       P1.
           GOBACK RAISING XSUB.
       P2.
           GOBACK RAISING XFCF.
       P3.
           GOBACK RAISING XIA.
       END PROGRAM K6GOS.
