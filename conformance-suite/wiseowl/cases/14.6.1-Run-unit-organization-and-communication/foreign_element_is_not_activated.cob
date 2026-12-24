      *>--- conformance-case
      *> id: foreign_element_is_not_activated
      *> rules: [GR-14.6.1-p5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.1: "the requirements for the relationship and
      *> interaction between the COBOL and the non-COBOL modules are
      *> defined by the implementor." WiseOwl COBOL's determination
      *> (docs/CONFORMANCE.md DOC-A.1-167): a .NET language is
      *> supported, and only as the activating element. A CALL resolves
      *> only a COBOL program: with checking on, the CALL of a name
      *> that no COBOL program has raises EC-PROGRAM-NOT-FOUND, and the
      *> run unit goes on. The row is ruled implementor-only
      *> (conformance-suite/implementor-only.json); this test pins the
      *> choice.
       >>TURN EC-PROGRAM CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FOREIGN23.
       PROCEDURE DIVISION.
       M1.
           CALL "SUITE-FOREIGN-ELEMENT"
               ON EXCEPTION
                   DISPLAY "NOT ACTIVATED "
                       FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
               NOT ON EXCEPTION
                   DISPLAY "ACTIVATED"
           END-CALL
           DISPLAY "GOES ON"
           STOP RUN.
