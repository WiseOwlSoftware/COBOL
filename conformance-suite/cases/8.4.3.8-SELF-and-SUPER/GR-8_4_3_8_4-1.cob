      *>--- conformance-case
      *> id: GR-8_4_3_8_4-1
      *> rules: [GR-8.4.3.8.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.8.4 GR1 (SELF and SUPER). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. ANIMAL INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. WHO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE "ANML" TO R.
       END METHOD WHO.
       IDENTIFICATION DIVISION.
       METHOD-ID. SPEAK.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 W PIC X(4).
       PROCEDURE DIVISION.
           INVOKE SELF "WHO" RETURNING W
           DISPLAY W.
       END METHOD SPEAK.
       END OBJECT.
       END CLASS ANIMAL.
       IDENTIFICATION DIVISION.
       CLASS-ID. DOG INHERITS FROM ANIMAL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ANIMAL.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. WHO OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE "DOG " TO R.
       END METHOD WHO.
       IDENTIFICATION DIVISION.
       METHOD-ID. SUPERWHO.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 W PIC X(4).
       PROCEDURE DIVISION.
           INVOKE SUPER "WHO" RETURNING W
           DISPLAY W.
       END METHOD SUPERWHO.
       IDENTIFICATION DIVISION.
       METHOD-ID. SUPERSPEAK.
       PROCEDURE DIVISION.
           INVOKE SUPER "SPEAK".
       END METHOD SUPERSPEAK.
       END OBJECT.
       END CLASS DOG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SELFSUP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ANIMAL
           CLASS DOG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE ANIMAL.
       01 D USAGE OBJECT REFERENCE DOG.
       PROCEDURE DIVISION.
           INVOKE ANIMAL "NEW" RETURNING A
           INVOKE DOG "NEW" RETURNING D
           INVOKE A "SPEAK"
           INVOKE D "SPEAK"
           INVOKE D "SUPERWHO"
           INVOKE D "SUPERSPEAK"
           STOP RUN.
       END PROGRAM SELFSUP.
