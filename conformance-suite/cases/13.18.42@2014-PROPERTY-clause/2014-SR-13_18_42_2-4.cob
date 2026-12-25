      *>--- conformance-case
      *> id: 2014-SR-13_18_42_2-4
      *> rules: [2014-SR-13.18.42.2-4, 2002-SR-13.16.40.2-4,
      *>    SR-13.18.42.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_18_42_2-4-legal
      *> source-format: fixed
      *>---
      *> §2014:13.18.42.2 SR4, §2002:13.16.40.2 SR4 and
      *> §2023:13.18.42.3 SR4: "The data-name for the subject of the
      *> entry shall not be the same as a property-name defined in a
      *> superclass." N of class CC is a property-name of CA, the
      *> superclass of its superclass CB. Fails if only the class
      *> named in the INHERITS phrase is searched.
       IDENTIFICATION DIVISION.
       CLASS-ID. CA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 1 PROPERTY.
       END OBJECT.
       END CLASS CA.

       IDENTIFICATION DIVISION.
       CLASS-ID. CB INHERITS FROM CA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CA.
       IDENTIFICATION DIVISION.
       OBJECT.

       END OBJECT.
       END CLASS CB.

       IDENTIFICATION DIVISION.
       CLASS-ID. CC INHERITS FROM CB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CB.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 N PIC 9 VALUE 2 PROPERTY.
       END OBJECT.
       END CLASS CC.
