      *>--- conformance-case
      *> id: g2002-interface-inherits-itself-through-two-interfaces-control
      *> rules: [SR-11.6.3-3, 2014-SR-11.6.2-3, 2002-SR-11.5.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2002-interface-inherits-itself-through-two-interfaces:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. CYIFABK INHERITS FROM CYIFBBK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE CYIFBBK.
       END INTERFACE CYIFABK.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. CYIFBBK INHERITS FROM CYIFCBK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE CYIFCBK.
       END INTERFACE CYIFBBK.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. CYIFCBK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE CYIFABK.
       END INTERFACE CYIFCBK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CYIFMBK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM CYIFMBK.
