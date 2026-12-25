      *>--- conformance-case
      *> id: 2014-SR-13_18_42_2-5-2
      *> rules: [2014-SR-13.18.42.2-5, SR-13.18.42.3-5]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-13_18_42_2-5-legal-2
      *> source-format: fixed
      *>---
      *> §2014:13.18.42.2 SR5 and §2023:13.18.42.3 SR5: in a constant
      *> record "the SET phrase shall be specified". K is subordinate
      *> to one and has PROPERTY WITH NO GET, which is the GET phrase.
      *> Fails if any NO phrase satisfies the check.
       IDENTIFICATION DIVISION.
       CLASS-ID. C1 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C CONSTANT RECORD.
<<        05 K PIC 9 VALUE 1 PROPERTY WITH NO GET.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS C1.
