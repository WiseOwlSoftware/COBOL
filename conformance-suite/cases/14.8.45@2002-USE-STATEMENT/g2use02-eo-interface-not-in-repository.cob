      *>--- conformance-case
      *> id: g2use02-eo-interface-not-in-repository
      *> rules: [SR-14.9.49.3-17, 2014-SR-14.9.45.2-17,
      *>     2002-SR-14.8.45.2-17]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: use-exception-object-refusal-control
      *> source-format: fixed
      *>---
      *> ISO 14.9.49.3 SR17: "Interface-name-1 shall be the name of an
      *> interface specified in the REPOSITORY paragraph." The marked
      *> line breaks it: the interface is not specified in the
      *> REPOSITORY paragraph.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4UEI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C4UEICA
           INTERFACE C4UEIIA.
       PROCEDURE DIVISION.
       DECLARATIVES.
       E1 SECTION. USE AFTER EXCEPTION OBJECT C4UEICA.
       E1P.
           CONTINUE.
<<     E2 SECTION. USE AFTER EXCEPTION OBJECT C4UEIIB.
       E2P.
           CONTINUE.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM C4UEI.
       IDENTIFICATION DIVISION.
       CLASS-ID. C4UEICA.
       END CLASS C4UEICA.
       IDENTIFICATION DIVISION.
       CLASS-ID. C4UEICB.
       END CLASS C4UEICB.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. C4UEIIA.
       END INTERFACE C4UEIIA.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. C4UEIIB.
       END INTERFACE C4UEIIB.
