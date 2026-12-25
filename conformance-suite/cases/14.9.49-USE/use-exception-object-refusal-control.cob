      *>--- conformance-case
      *> id: use-exception-object-refusal-control
      *> rules: [SR-14.9.49.3-16, 2014-SR-14.9.45.2-16,
      *>     2002-SR-14.8.45.2-16, SR-14.9.49.3-17,
      *>     2014-SR-14.9.45.2-17, 2002-SR-14.8.45.2-17]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The legal twin of a USE AFTER EXCEPTION OBJECT statement
      *> naming a class or an interface the REPOSITORY paragraph does
      *> not specify (ISO 14.9.49.3 SR16 and SR17): both names are
      *> specified there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4UEO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C4UEOCA
           INTERFACE C4UEOIA.
       PROCEDURE DIVISION.
       DECLARATIVES.
       E1 SECTION. USE AFTER EXCEPTION OBJECT C4UEOCA.
       E1P.
           CONTINUE.
       E2 SECTION. USE AFTER EXCEPTION OBJECT C4UEOIA.
       E2P.
           CONTINUE.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM C4UEO.
       IDENTIFICATION DIVISION.
       CLASS-ID. C4UEOCA.
       END CLASS C4UEOCA.
       IDENTIFICATION DIVISION.
       CLASS-ID. C4UEOCB.
       END CLASS C4UEOCB.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. C4UEOIA.
       END INTERFACE C4UEOIA.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. C4UEOIB.
       END INTERFACE C4UEOIB.
