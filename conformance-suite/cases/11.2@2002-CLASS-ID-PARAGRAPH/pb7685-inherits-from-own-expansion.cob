      *>--- conformance-case
      *> id: pb7685-inherits-from-own-expansion
      *> rules: [2002-SR-11.2.2-4, SR-11.3.3-3, 2014-SR-11.3.2-3]
      *> source-format: fixed
      *>---
      *> kb/Work PB7685 - the parameterized class PB7685P inherits from
      *> PB7685X, which a program of the group declares as an expansion
      *> of PB7685P. §2002:11.2.2 SR4: "Class-name-2 shall not be the
      *> name of a parameterized class that expands class-name-1
      *> directly or indirectly." PB7685P is not PB7685X, so SR3 (the
      *> class itself) is not the rule the definition breaks at 2002.
      *> COBOL-2014 and COBOL-2023 have no such sentence: the class the
      *> expansion declares, PB7685X, would name itself (§2014:11.3.2
      *> SR3, §2023:11.3.3 SR3).
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7685A.
       END CLASS PB7685A.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7685P INHERITS FROM PB7685X USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7685X
           CLASS T.
       END CLASS PB7685P.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7685M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7685A
           CLASS PB7685P
           CLASS PB7685X EXPANDS PB7685P USING PB7685A.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM PB7685M.
