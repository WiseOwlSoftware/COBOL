      *>--- conformance-case
      *> id: property_named_as_a_data_item_of_the_second_superclass
      *> rules: [SR-13.18.42.3-4, 2014-SR-13.18.42.2-4,
      *>    2002-SR-13.16.40.2-4]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> The control of property-named-as-one-of-the-second-superclass:
      *> the same classes, and Q of the second superclass has no
      *> PROPERTY clause. §2023:13.18.42.3 SR4 (§2014:13.18.42.2 SR4,
      *> §2002:13.16.40.2 SR4) speaks of "a property-name defined in a
      *> superclass"; this Q is only a data-name there. Fails if every
      *> data-name of a superclass is refused.
       IDENTIFICATION DIVISION.
       CLASS-ID. PSEKA.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P PIC 9 PROPERTY.
       END OBJECT.
       END CLASS PSEKA.
       IDENTIFICATION DIVISION.
       CLASS-ID. PSEKB.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  Q PIC 9.
       END OBJECT.
       END CLASS PSEKB.
       IDENTIFICATION DIVISION.
       CLASS-ID. PSEKC INHERITS FROM PSEKA PSEKB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PSEKA
           CLASS PSEKB.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  Q PIC 9 PROPERTY.
       END OBJECT.
       END CLASS PSEKC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSEKM.
       PROCEDURE DIVISION.
       M-P.
           DISPLAY "COMPILED"
           STOP RUN.
       END PROGRAM PSEKM.
