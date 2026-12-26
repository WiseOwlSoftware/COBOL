      *>--- conformance-case
      *> id: superclass-class-name-not-visible-control
      *> rules: [SR-9.3.9-p5, 2014-SR-9.3.9-p5, 2002-SR-9.3.9-p5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of superclass-class-name-not-visible: the subclass
      *> writes the CLASS clause itself, so the word is its own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCNKM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS SCNKB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE SCNKB.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE SCNKB "NEW" RETURNING O
           INVOKE O "TEST-A"
           INVOKE O "TEST-B"
           STOP RUN.
       END PROGRAM SCNKM.
       IDENTIFICATION DIVISION.
       CLASS-ID. SCNKA INHERITS FROM BASE.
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
       END CLASS SCNKA.
       IDENTIFICATION DIVISION.
       CLASS-ID. SCNKB INHERITS FROM SCNKA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS VOWELS IS "A" "E".
       REPOSITORY.
           CLASS SCNKA.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "A".
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. TEST-B.
       PROCEDURE DIVISION.
           IF W IS VOWELS
               DISPLAY "B: VOWEL"
           END-IF.
       END METHOD TEST-B.
       END OBJECT.
       END CLASS SCNKB.
