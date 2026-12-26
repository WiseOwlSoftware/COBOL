      *>--- conformance-case
      *> id: exception_names_are_user_words_elsewhere
      *> rules: [SR-8.10-p2, 2014-SR-8.10-p2, 2002-SR-8.10-p2,
      *>    2002-SR-8.3.1.1-2, 2014-SR-8.3.1.1-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.10 p2: "All exception-names are context-sensitive
      *> because they may appear only following" RAISE, RAISING, USE
      *> EXCEPTION and TURN, and from 2023 WHEN of PERFORM. Anywhere
      *> else such a word "is treated as a user-defined word" (8.10
      *> p1; the same at 2002 and 2014). Here
      *> EC-DATA-CONVERSION (a level-3 name), EC-SIZE (level 2) and
      *> EC-ALL (level 1) are data-names and EC-BOUND a paragraph-name,
      *> while EC-DATA-CONVERSION is the exception-name in the TURN
      *> directive, the USE statement and the RAISE statement of the
      *> same program.
      *> Fails if an exception-name is reserved, so that an entry or
      *> the paragraph is refused, or if the data-name hides the
      *> exception-name, so that CONDITION RAISED is not displayed.
       >>TURN EC-DATA-CONVERSION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECUSERW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EC-DATA-CONVERSION PIC X(7) VALUE "LEVEL 3".
       01  EC-SIZE PIC X(7) VALUE "SPACES".
       01  EC-ALL PIC X(7) VALUE "LEVEL 1".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-CONVERSION.
       D-P.
           DISPLAY "CONDITION RAISED".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE "LEVEL 2" TO EC-SIZE
           DISPLAY EC-DATA-CONVERSION
           DISPLAY EC-SIZE
           DISPLAY EC-ALL
           PERFORM EC-BOUND
           RAISE EXCEPTION EC-DATA-CONVERSION
           DISPLAY EC-DATA-CONVERSION
           STOP RUN.
       EC-BOUND.
           DISPLAY "PARAGRAPH EC-BOUND".
