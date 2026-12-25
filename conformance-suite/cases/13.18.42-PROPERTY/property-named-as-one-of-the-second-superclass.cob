      *>--- conformance-case
      *> id: property-named-as-one-of-the-second-superclass
      *> rules: [SR-13.18.42.3-4, 2014-SR-13.18.42.2-4,
      *>    2002-SR-13.16.40.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control:
      *>    property_named_as_a_data_item_of_the_second_superclass
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:13.18.42.3 SR4 (§2014:13.18.42.2 SR4, §2002:13.16.40.2
      *> SR4): "The data-name for the subject of the entry shall not be
      *> the same as a property-name defined in a superclass." The
      *> class has two superclasses, and Q is a property-name of the
      *> second. Fails if only the first class of the INHERITS phrase
      *> is searched.
       IDENTIFICATION DIVISION.
       CLASS-ID. PSECA.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P PIC 9 PROPERTY.
       END OBJECT.
       END CLASS PSECA.
       IDENTIFICATION DIVISION.
       CLASS-ID. PSECB.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  Q PIC 9 PROPERTY.
       END OBJECT.
       END CLASS PSECB.
       IDENTIFICATION DIVISION.
       CLASS-ID. PSECC INHERITS FROM PSECA PSECB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PSECA
           CLASS PSECB.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  Q PIC 9 PROPERTY.
       END OBJECT.
       END CLASS PSECC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSECM.
       PROCEDURE DIVISION.
       M-P.
           DISPLAY "COMPILED"
           STOP RUN.
       END PROGRAM PSECM.
