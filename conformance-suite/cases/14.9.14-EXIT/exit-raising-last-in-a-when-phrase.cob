      *>--- conformance-case
      *> id: exit-raising-last-in-a-when-phrase
      *> rules: [SR-14.9.14.3-6]
      *> accept: {from: 2023}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:14.9.14.3 SR6 permits the LAST phrase in a WHEN phrase of
      *> a PERFORM statement. The addition overflows N,
      *> EC-SIZE-TRUNCATION is raised and its WHEN phrase runs; EXIT
      *> PROGRAM with LAST ends the called program and, by
      *> §2023:14.9.18.4 GR1b3a, the condition is set to exist in the
      *> caller, whose declarative runs and stops the run. Neither
      *> NOT-REACHED line may appear.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXLWHEN.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DC SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-TRUNCATION.
       DC-P.
           DISPLAY "CALLER-DECL"
           STOP RUN.
       END DECLARATIVES.
       MC SECTION.
       MAIN.
       >>TURN EC-SIZE-TRUNCATION CHECKING ON
           CALL "EXLWHENS"
           DISPLAY "NOT-REACHED-CALLER"
           STOP RUN.
       END PROGRAM EXLWHEN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXLWHENS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 9.
       PROCEDURE DIVISION.
       MAIN.
       >>TURN EC-SIZE-TRUNCATION CHECKING ON
           PERFORM
               ADD 1 TO N
           WHEN EC-SIZE-TRUNCATION
               DISPLAY "IN-WHEN"
               EXIT PROGRAM RAISING LAST EXCEPTION
           END-PERFORM
           DISPLAY "NOT-REACHED-SUB".
       END PROGRAM EXLWHENS.
