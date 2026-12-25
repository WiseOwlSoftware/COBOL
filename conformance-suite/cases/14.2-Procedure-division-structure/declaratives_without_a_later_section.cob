      *>--- conformance-case
      *> id: declaratives_without_a_later_section
      *> rules: [FMT-14.2.1, 2014-FMT-14.2.1, 2002-FMT-14.1.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.2.1, format 1 (§2014:14.2.1 and §2002:14.1.1
      *> likewise): the sections after END DECLARATIVES stand in
      *> brackets, so a procedure division may end there. NOSECS has
      *> declaratives alone: the call executes no statement of it,
      *> since execution begins with the first statement "excluding
      *> declaratives" (14.2.3 GR1). A compiler that requires a section
      *> after END DECLARATIVES refuses the program; one that begins in
      *> the declaratives displays DECLARATIVE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOSECM.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "NOSECS"
           DISPLAY "BACK"
           STOP RUN.
       END PROGRAM NOSECM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOSECS.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       D1-P.
           DISPLAY "DECLARATIVE".
       END DECLARATIVES.
       END PROGRAM NOSECS.
