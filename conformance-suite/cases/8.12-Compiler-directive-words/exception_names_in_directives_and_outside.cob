      *>--- conformance-case
      *> id: exception_names_in_directives_and_outside
      *> rules: [SR-8.12-p2, 2014-SR-8.12-p2, 2002-SR-8.12-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.12: "all of the exception-names specified in
      *> 14.6.13.1, Exception conditions, are reserved in the context
      *> of compiler directives." In the directive TURN they are
      *> written as what they are, exception-names. The reservation is
      *> for the directives alone: in the program EC-SIZE,
      *> EC-BOUND-SUBSCRIPT and EC-ALL are user-defined words, for none
      *> is in the list of §2023:8.9. EC-SIZED, which is no
      *> exception-name, is a compilation-variable-name.
      *> pb1366-define-name-is-directive-word-exception-name shows the
      *> refusal of EC-SIZE there.
      *> Fails if an exception-name is refused in TURN, is reserved
      *> outside the directives, or if a word that only begins like one
      *> is reserved.
       >>DEFINE EC-SIZED AS 7
       >>TURN EC-SIZE EC-BOUND-SUBSCRIPT CHECKING OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BECN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EC-SIZE PIC X(4) VALUE "SIZE".
       01  EC-BOUND-SUBSCRIPT PIC X(5) VALUE "BOUND".
       01  EC-ALL PIC X(3) VALUE "ALL".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY EC-SIZE " " EC-BOUND-SUBSCRIPT " " EC-ALL
       >>IF EC-SIZED = 7
           DISPLAY "SEVEN"
       >>ELSE
           DISPLAY "ANOTHER VALUE"
       >>END-IF
           STOP RUN.
