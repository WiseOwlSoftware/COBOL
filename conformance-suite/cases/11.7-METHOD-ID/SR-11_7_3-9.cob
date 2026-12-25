      *>--- conformance-case
      *> id: SR-11_7_3-9
      *> rules: [SR-11.7.3-9, GR-9.3.5.2-p1, GR-9.3.6-p1, SR-9.3.9-p3,
      *>    2014-SR-11.7.2-9, 2014-FMT-14.2.1, 2014-GR-9.3.6-p1,
      *>    2014-GR-9.3.5.1-p1, 2014-SR-9.3.9-p3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:11.7.3 SR9 (METHOD-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Animal INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Speak.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LS-N    PIC 9.
       01  LS-TEXT PIC X(5).
       PROCEDURE DIVISION USING BY REFERENCE LS-N
           RETURNING LS-TEXT.
           MOVE "ANIM" TO LS-TEXT(1:4)
           MOVE LS-N TO LS-TEXT(5:1)
           GOBACK.
       END METHOD Speak.
       END OBJECT.
       END CLASS Animal.
       IDENTIFICATION DIVISION.
       CLASS-ID. Dog INHERITS FROM Animal.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Animal.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Speak OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LS-N    PIC 9.
       01  LS-TEXT PIC X(5).
       PROCEDURE DIVISION USING BY REFERENCE LS-N
           RETURNING LS-TEXT.
           MOVE "WOOF" TO LS-TEXT(1:4)
           MOVE LS-N TO LS-TEXT(5:1)
           GOBACK.
       END METHOD Speak.
       END OBJECT.
       END CLASS Dog.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Animal
           CLASS Dog.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OBJ USAGE OBJECT REFERENCE Animal.
       01  RES PIC X(5).
       01  N   PIC 9 VALUE 2.
       PROCEDURE DIVISION.
           INVOKE Animal "New" RETURNING OBJ
           INVOKE OBJ "Speak" USING BY REFERENCE N RETURNING RES
           DISPLAY RES
           INVOKE Dog "New" RETURNING OBJ
           INVOKE OBJ "Speak" USING BY REFERENCE N RETURNING RES
           DISPLAY RES
           STOP RUN.
       END PROGRAM MAINPROG.
