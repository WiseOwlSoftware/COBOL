      *>--- conformance-case
      *> id: pb6236-skeleton-interface-inherits-conflicting-prototypes
      *> rules: [SR-11.6.3-5, 2014-SR-11.6.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6236 - ISO/IEC 1989:2023 section 11.6.3 SR5: "If a
      *> given method-name is inherited from more than one interface,
      *> the method prototype in each inherited interface shall be such
      *> that this interface conforms to all inherited interfaces."
      *>   cite.py: OK  11.6.3 SR5  (Syntax rules)
      *> P6236DC is parameterized (USING T) and nothing expands it.  It
      *> inherits SPEAK from P6236DA (one formal) and from P6236DB (none),
      *> and one method SPEAK cannot conform to both (9.3.8.2.3 rule 1:
      *> the same number of formal parameters).  COBOL2762 on P6236DC,
      *> as for an interface with no USING clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6236DM.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM P6236DM.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. P6236DA.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 9.
       PROCEDURE DIVISION USING X.
       END METHOD SPEAK.
       END INTERFACE P6236DA.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. P6236DB.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE P6236DB.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. P6236DC INHERITS FROM P6236DA P6236DB USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE P6236DA
           INTERFACE P6236DB
           CLASS T.
       END INTERFACE P6236DC.
