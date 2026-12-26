      *>--- conformance-case
      *> id: call_of_the_indirectly_containing_program
      *> rules: [2002-SR-8.4.5.7-p1, 2014-SR-8.4.5.7-p1,
      *>    SR-8.4.6.8-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.4.6.8 (§2014:8.4.5.7, §2002:8.4.5.7): a
      *> program-prototype-name referenced within a source element is
      *> "either the program-name of a containing program definition
      *> or a program-prototype-name declared in the REPOSITORY
      *> paragraph". CIPOUT contains CIPMID, which contains CIPINN,
      *> so CIPOUT contains CIPINN indirectly; there is no REPOSITORY
      *> paragraph. CIPINN calls CIPOUT, which counts its
      *> activations: 1, then 2, and the second time it calls
      *> nothing. Fails if only the directly containing program is
      *> known by its name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CIPOUT IS RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 0.
       01 K-E PIC X.
       PROCEDURE DIVISION.
       P1.
           ADD 1 TO K
           MOVE K TO K-E
           DISPLAY "OUTER " K-E
           IF K < 2
               CALL "CIPMID"
           END-IF
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CIPMID.
       PROCEDURE DIVISION.
       P2.
           DISPLAY "MIDDLE"
           CALL "CIPINN"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CIPINN.
       PROCEDURE DIVISION.
       P3.
           DISPLAY "INNER"
           CALL CIPOUT
           GOBACK.
       END PROGRAM CIPINN.
       END PROGRAM CIPMID.
       END PROGRAM CIPOUT.
