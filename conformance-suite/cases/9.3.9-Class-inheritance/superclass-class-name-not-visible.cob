      *>--- conformance-case
      *> id: superclass-class-name-not-visible
      *> rules: [SR-9.3.9-p5, 2014-SR-9.3.9-p5, 2002-SR-9.3.9-p5]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "the statement refers to a name
      *>    that the class does not see"}
      *> control: superclass-class-name-not-visible-control
      *> source-format: fixed
      *>---
      *> §2023:9.3.9 p5 (the same words in 2002 and 2014): "User-defined
      *> words in an inherited class are not visible in the subclass."
      *> VOWELS is a class-name of the SPECIAL-NAMES paragraph of the
      *> superclass. A method of the subclass, which has no such
      *> paragraph, refers to it.
      *> Fails if the names of the superclass's SPECIAL-NAMES paragraph
      *> are in the scope of the subclass.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCNFM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS SCNFB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE SCNFB.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE SCNFB "NEW" RETURNING O
           INVOKE O "TEST-A"
           INVOKE O "TEST-B"
           STOP RUN.
       END PROGRAM SCNFM.
       IDENTIFICATION DIVISION.
       CLASS-ID. SCNFA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS VOWELS IS "A" "E".
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC X VALUE "E".
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. TEST-A.
       PROCEDURE DIVISION.
           IF V IS VOWELS
               DISPLAY "A: VOWEL"
           END-IF.
       END METHOD TEST-A.
       END OBJECT.
       END CLASS SCNFA.
       IDENTIFICATION DIVISION.
       CLASS-ID. SCNFB INHERITS FROM SCNFA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS SCNFA.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "A".
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. TEST-B.
       PROCEDURE DIVISION.
<<         IF W IS VOWELS
               DISPLAY "B: VOWEL"
           END-IF.
       END METHOD TEST-B.
       END OBJECT.
       END CLASS SCNFB.
