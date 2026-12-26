      *>--- conformance-case
      *> id: activation_sets_the_sequence_of_a_function_and_a_method
      *> rules: [GR-14.6.2.2-p5, 2014-GR-14.6.2.1.1-p5,
      *>    2002-GR-14.5.2.1.1-p5, GR-12.3.4-1, 2014-GR-12.3.3-1,
      *>    GR-12.3.6.4-1, 2014-GR-12.3.5.3-1, 2002-GR-12.2.5.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.6.2.2 (§2014:14.6.2.1.1 and §2002:14.5.2.1.1
      *> likewise): "Whenever an instance of a function, method, or
      *> program is activated, the control mechanisms for all PERFORM
      *> statements contained in that instance of the function, method,
      *> or program are set to their initial states and the initial
      *> program collating sequences are in effect."
      *> STANDARD-1 has A before B in the program; REV has B before A in
      *> the function and in the class of the method. Each is activated
      *> twice, and the program compares after each return. LOW-VALUE in
      *> a statement of the method is the character of the lowest
      *> position in its sequence, B. Fails if a function or a method
      *> has the sequence of the element that activates it, or leaves
      *> its own in effect there.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. M503CF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS REV.
       SPECIAL-NAMES.
           ALPHABET REV IS "B" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X VALUE "A".
       01  B PIC X VALUE "B".
       LINKAGE SECTION.
       01  R PIC X(3).
       PROCEDURE DIVISION RETURNING R.
       F-P.
           IF A > B MOVE "REV" TO R ELSE MOVE "ISO" TO R END-IF
           GOBACK.
       END FUNCTION M503CF.
       IDENTIFICATION DIVISION.
       CLASS-ID. M503CC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS REV.
       SPECIAL-NAMES.
           ALPHABET REV IS "B" "A".
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  L PIC X.
       PROCEDURE DIVISION.
       M-P.
           MOVE LOW-VALUE TO L
           IF L = "B" DISPLAY "METHOD REV" ELSE DISPLAY "METHOD ISO"
           END-IF
           GOBACK.
       END METHOD SHOW.
       END FACTORY.
       END CLASS M503CC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M503CM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-A.
       SPECIAL-NAMES.
           ALPHABET ISO-A IS STANDARD-1.
       REPOSITORY.
           FUNCTION M503CF
           CLASS M503CC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X VALUE "A".
       01  B PIC X VALUE "B".
       01  W PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM 2 TIMES
               MOVE FUNCTION M503CF TO W
               DISPLAY "FUNCTION " W
               IF A < B DISPLAY "MAIN ISO" ELSE DISPLAY "MAIN REV"
               END-IF
               INVOKE M503CC "SHOW"
               IF A < B DISPLAY "MAIN ISO" ELSE DISPLAY "MAIN REV"
               END-IF
           END-PERFORM
           STOP RUN.
       END PROGRAM M503CM.
