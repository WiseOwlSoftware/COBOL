      *>--- conformance-case
      *> id: e85-perform-test-after-until-repeats
      *> rules: [1985-GR-VI.6.21.4-10]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.21.4 GR10 c, format 3: "The specified set of
      *> statements is performed until the condition specified by the
      *> UNTIL phrase is true." and "If the TEST AFTER phrase is
      *> specified, the PERFORM statement functions as if the TEST
      *> BEFORE phrase were specified except that the condition is
      *> tested after the specified set of statements has been
      *> executed."
      *> BUMP adds 1 to C and shows it. C = 3 is false after the first
      *> and the second execution, so BUMP is executed again; it is
      *> true after the third one: 1, 2, 3. The in-line PERFORM adds 2
      *> to C from 0 until C > 3: 2, 4.
      *> Fails if the set of statements is executed once and the false
      *> condition does not bring it back (1 alone, 2 alone).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85PFAFT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C PIC 9 VALUE 0.
       01  C-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM BUMP WITH TEST AFTER UNTIL C = 3.
           MOVE C TO C-E.
           DISPLAY "PROCEDURE ENDS WITH " C-E.
           MOVE 0 TO C.
           PERFORM WITH TEST AFTER UNTIL C > 3
               ADD 2 TO C
               MOVE C TO C-E
               DISPLAY "IN LINE " C-E
           END-PERFORM.
           DISPLAY "IN LINE ENDS WITH " C-E.
           STOP RUN.
       BUMP.
           ADD 1 TO C.
           MOVE C TO C-E.
           DISPLAY "PROCEDURE " C-E.
