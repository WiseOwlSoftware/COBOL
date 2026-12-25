      *>--- conformance-case
      *> id: use-eo-class-not-in-repository
      *> rules: [SR-14.9.49.3-16, 2014-SR-14.9.45.2-16,
      *>     2002-SR-14.8.45.2-16]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: use-exception-object-refusal-control
      *> source-format: fixed
      *>---
      *> ISO 14.9.49.3 SR16: "Object-class-name-1 shall be the name of
      *> a class specified in the REPOSITORY paragraph." The marked
      *> line breaks it: the class is not specified in the REPOSITORY
      *> paragraph.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4UEC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C4UECCA
           INTERFACE C4UECIA.
       PROCEDURE DIVISION.
       DECLARATIVES.
<<     E1 SECTION. USE AFTER EXCEPTION OBJECT C4UECCB.
       E1P.
           CONTINUE.
       E2 SECTION. USE AFTER EXCEPTION OBJECT C4UECIA.
       E2P.
           CONTINUE.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM C4UEC.
       IDENTIFICATION DIVISION.
       CLASS-ID. C4UECCA.
       END CLASS C4UECCA.
       IDENTIFICATION DIVISION.
       CLASS-ID. C4UECCB.
       END CLASS C4UECCB.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. C4UECIA.
       END INTERFACE C4UECIA.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. C4UECIB.
       END INTERFACE C4UECIB.
