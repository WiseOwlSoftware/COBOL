      *>--- conformance-case
      *> id: 2002-SR-14_1_2-10-2
      *> rules: [2002-SR-14.1.2-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.1.2 SR10: "Formats 1 and 2 may be specified in a
      *> source element if and only if that source element is a
      *> function definition, a function prototype definition, a
      *> method definition, a program definition, or a program
      *> prototype definition." The definitions with statements are
      *> in 2002-SR-14_1_2-10. Here the two prototype definitions
      *> have a procedure division of format 2: its header, and no
      *> statement. The program uses both.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PDPROTF IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
       END FUNCTION PDPROTF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PDPROTP IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4).
       PROCEDURE DIVISION USING L.
       END PROGRAM PDPROTP.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PDPROTF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
       MAIN-P.
           MOVE "FUNC" TO R
           GOBACK.
       END FUNCTION PDPROTF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PDPROTM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PDPROTF
           PROGRAM PDPROTP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE PDPROTF TO W
           DISPLAY "FUNCTION " W
           CALL PDPROTP USING W
           STOP RUN.
       END PROGRAM PDPROTM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PDPROTP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(4).
       PROCEDURE DIVISION USING L.
       MAIN-P.
           DISPLAY "PROGRAM " L
           GOBACK.
       END PROGRAM PDPROTP.
