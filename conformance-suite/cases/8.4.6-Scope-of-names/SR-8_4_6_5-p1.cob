      *>--- conformance-case
      *> id: SR-8_4_6_5-p1
      *> rules: [SR-8.4.6.5-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.5: INVOKE and an inline invocation reference a
      *> method-name; CALL does not.
       IDENTIFICATION DIVISION.
       CLASS-ID. GREETER.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GREET.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-RESULT PIC X(5).
       PROCEDURE DIVISION RETURNING LS-RESULT.
           MOVE "HELLO" TO LS-RESULT.
       END METHOD GREET.
       END FACTORY.
       END CLASS GREETER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GREETER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC X(5) VALUE SPACES.
       PROCEDURE DIVISION.
           INVOKE GREETER "GREET" RETURNING WS-R
           DISPLAY WS-R
           CALL "GREET"
               ON EXCEPTION DISPLAY "GREET IS NOT A PROGRAM"
               NOT ON EXCEPTION DISPLAY "CALL FOUND GREET"
           END-CALL
           MOVE SPACES TO WS-R
           MOVE GREETER :: "GREET" TO WS-R
           DISPLAY WS-R
           STOP RUN.
       END PROGRAM MAINPROG.
