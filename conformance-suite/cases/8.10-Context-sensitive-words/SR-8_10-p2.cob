      *>--- conformance-case
      *> id: SR-8_10-p2
      *> rules: [SR-8.10-p2]
      *> accept: {from: 2023}
      *> requires: [A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.10. An exception-name is a user-defined word outside
      *> its context. An output test: the program must translate and run
      *> at 2023 and DISPLAY exactly the lines its .out holds.
       >>TURN EC-SIZE-OVERFLOW CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXCUSR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EC-SIZE-OVERFLOW PIC X(3) VALUE "ABC".
       01 EC-ALL PIC X VALUE "D".
       01 N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-OVERFLOW.
       H-P.
           DISPLAY "CAUGHT " EC-SIZE-OVERFLOW.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       EC-I-O.
           DISPLAY EC-SIZE-OVERFLOW EC-ALL.
           COMPUTE N = 9 + 9.
           PERFORM EC-ARGUMENT.
           STOP RUN.
       EC-ARGUMENT.
           RAISE EXCEPTION EC-SIZE-OVERFLOW.
           DISPLAY "END".
