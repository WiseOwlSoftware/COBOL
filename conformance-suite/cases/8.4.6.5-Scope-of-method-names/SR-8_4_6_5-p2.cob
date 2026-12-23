      *>--- conformance-case
      *> id: SR-8_4_6_5-p2
      *> rules: [SR-8.4.6.5-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.6.5. The same signature twice in one half of a class.
      *> A refusal: WiseOwl refuses the program at 2023 with COBOL0822;
      *> a compiler that accepts it fails.
       IDENTIFICATION DIVISION.
       CLASS-ID. FDUP INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
           DISPLAY "A".
       END METHOD SHOW.
       METHOD-ID. show.
       PROCEDURE DIVISION.
           DISPLAY "B".
       END METHOD show.
       END FACTORY.
       END CLASS FDUP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDM.
       PROCEDURE DIVISION.
           DISPLAY "BAD".
           STOP RUN.
       END PROGRAM FDM.
