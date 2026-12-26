      *>--- conformance-case
      *> id: strong14_when_phrase_enables_size_checking
      *> rules: [GR-14.7.5-p1, GR-14.6.13.1.3-4]
      *> accept: {from: 2023}
      *> termination: error
      *> requires: [A.3-46, A.3-44]
      *> source-format: fixed
      *>---
      *> §2023:14.7.5: checking of a size error condition may be
      *> enabled by "using a TURN directive or a WHEN phrase of a
      *> PERFORM statement to turn on checking for the EC-SIZE
      *> exception condition". No TURN directive is written, so the
      *> condition is raised only because the WHEN phrase enables the
      *> checking. The statement in the phrase is executed, and the run
      *> unit ends abnormally after it, because EC-SIZE-ZERO-DIVIDE is
      *> fatal and no RESUME is executed (§2023:14.9.28.4 GR20,
      *> 14.6.13.1.3 item 4). A compiler that does not take the phrase
      *> for an enabling one does not print the last line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14WSZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Z PIC 9 VALUE 0.
       01 R PIC 9 VALUE 7.
       01 R-X REDEFINES R PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               DISPLAY "BEFORE"
               COMPUTE R = 5 / Z
               DISPLAY "AFTER THE COMPUTE"
           WHEN EC-SIZE
               DISPLAY "R " R-X " " FUNCTION EXCEPTION-STATUS
           END-PERFORM
           DISPLAY "AFTER THE PERFORM"
           STOP RUN.
