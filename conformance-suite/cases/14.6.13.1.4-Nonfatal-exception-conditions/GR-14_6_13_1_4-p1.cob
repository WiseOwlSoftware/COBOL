      *>--- conformance-case
      *> id: GR-14_6_13_1_4-p1
      *> rules: [GR-14.6.13.1.4-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.13.1.4. The steps occur in the order specified. An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds.
       >>TURN EC-OVERFLOW-STRING EC-USER-W CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Q3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(2).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D SECTION.
           USE AFTER EXCEPTION CONDITION EC-OVERFLOW-STRING.
       D1.
           DISPLAY "DECL".
       E SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-W.
       E1.
           DISPLAY "DECL-W".
       END DECLARATIVES.
       M SECTION.
       M1.
           STRING "abcdef" DELIMITED SIZE INTO S
              ON OVERFLOW DISPLAY "PHRASE"
              NOT ON OVERFLOW DISPLAY "NOT"
           END-STRING.
           STRING "abcdef" DELIMITED SIZE INTO S
              NOT ON OVERFLOW DISPLAY "NOT"
           END-STRING.
           PERFORM
              RAISE EXCEPTION EC-USER-W
              DISPLAY "cont"
           WHEN EC-USER-W
              DISPLAY "WHEN"
           END-PERFORM.
           DISPLAY "end".
           STOP RUN.
