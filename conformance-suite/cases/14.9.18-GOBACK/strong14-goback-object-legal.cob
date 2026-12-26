      *>--- conformance-case
      *> id: strong14-goback-object-legal
      *> rules: [SR-14.9.18.3-4, 2014-SR-14.9.17.2-4, 2014-FMT-14.2.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.18.3 SR4: "Identifier-1 shall be an object
      *> reference, subject to the following constraints:" a) a class
      *> that the header specifies, or a subclass of one, with the same
      *> presence of FACTORY; b) an interface that conforms to one the
      *> header specifies; c) ACTIVE-CLASS in a class whose superclass
      *> the header specifies; d) not a universal object reference.
      *> (§2014:14.9.17.2 SR4 likewise.) Each GOBACK here meets them: a
      *> subclass, a factory object, an interface, an interface that
      *> inherits from the listed one, so conforms to it without being
      *> it, and an ACTIVE-CLASS reference, without FACTORY in method M
      *> and with it in method N. The control of the flagged tests. Fails if any of
      *> them is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14GOM.
       PROCEDURE DIVISION.
           DISPLAY "GOBACK RAISING OBJECT"
           GOBACK.
       END PROGRAM S14GOM.
       IDENTIFICATION DIVISION.
       CLASS-ID. S14GCA.
       END CLASS S14GCA.
       IDENTIFICATION DIVISION.
       CLASS-ID. S14GCF.
       END CLASS S14GCF.
       IDENTIFICATION DIVISION.
       CLASS-ID. S14GCC.
       END CLASS S14GCC.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. S14GIA.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE S14GIA.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. S14GIX.
       END INTERFACE S14GIX.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. S14GIB INHERITS FROM S14GIA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE S14GIA.
       END INTERFACE S14GIB.
       IDENTIFICATION DIVISION.
       CLASS-ID. S14GCB INHERITS FROM S14GCA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S14GCA
           CLASS S14GCC.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RAISING S14GCA. GOBACK RAISING A.
       END METHOD M.
       METHOD-ID. N.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       PROCEDURE DIVISION RAISING FACTORY OF S14GCA.
           GOBACK RAISING A.
       END METHOD N.
       END OBJECT.
       END CLASS S14GCB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14GOS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S14GCA
           CLASS S14GCB
           CLASS S14GCC
           CLASS S14GCF
           INTERFACE S14GIA
           INTERFACE S14GIB
           INTERFACE S14GIX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XSUB USAGE OBJECT REFERENCE S14GCB.
       01 XOTHER USAGE OBJECT REFERENCE S14GCC.
       01 XFCA USAGE OBJECT REFERENCE FACTORY OF S14GCA.
       01 XCF USAGE OBJECT REFERENCE S14GCF.
       01 XFCF USAGE OBJECT REFERENCE FACTORY OF S14GCF.
       01 XIA USAGE OBJECT REFERENCE S14GIA.
       01 XIB USAGE OBJECT REFERENCE S14GIB.
       01 XIX USAGE OBJECT REFERENCE S14GIX.
       01 XU USAGE OBJECT REFERENCE.
       01 XN PIC X(4).
       PROCEDURE DIVISION RAISING S14GCA FACTORY OF S14GCF S14GIA.
       P1.
           GOBACK RAISING XSUB.
       P2.
           GOBACK RAISING XFCF.
       P3.
           GOBACK RAISING XIA.
       P4.
           GOBACK RAISING XIB.
       END PROGRAM S14GOS.
