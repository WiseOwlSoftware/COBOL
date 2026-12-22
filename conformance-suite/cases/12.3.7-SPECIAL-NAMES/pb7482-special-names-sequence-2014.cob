      *>--- conformance-case
      *> id: pb7482-special-names-sequence-2014
      *> rules: [FMT-12.3.7.2, 2014-FMT-12.3.6.1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> kb/Work PB7482. §2023:5.2.1 (§2014:5.2 the same): "The words,
      *> phrases, clauses, punctuation, and operands in each general
      *> format shall be written in the compilation group in the
      *> sequence given in the general format, unless otherwise
      *> specified by the rules of that format" (cite.py: OK), and no
      *> syntax rule of the SPECIAL-NAMES paragraph frees its order.
      *> §2023:12.3.7.2 and §2014:12.3.6.1 print CLASS, then
      *> DECIMAL-POINT, then the symbolic-characters-clause: this
      *> paragraph keeps that sequence, so it is accepted at 2014 and
      *> 2023. §2002:12.2.6.1 and §1985:VI.4.5.2 print the
      *> symbolic-characters-clause BEFORE CLASS, so the same paragraph
      *> is refused there (COBOL2987, wiseowl/diagnostics). The run
      *> shows both clauses took effect: "1F0A" is in the class and
      *> "1G0A" is not (§2023:12.3.7.4 GR12), and with DECIMAL-POINT IS
      *> COMMA the literal 1234,5 moved to PIC 9.999,99 edits as
      *> 1.234,50 (§2023:12.3.7.4 GR14). A compiler that refuses the
      *> paragraph, or ignores either clause, fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7482A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS PB7482-HEX IS "0" THRU "9" "A" THRU "F"
           DECIMAL-POINT IS COMMA
           SYMBOLIC CHARACTERS PB7482-SYM IS 66.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-HEX     PIC X(4) VALUE "1F0A".
       01  W-NOTHEX  PIC X(4) VALUE "1G0A".
       01  W-EDIT    PIC 9.999,99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF W-HEX IS PB7482-HEX
               DISPLAY "1F0A HEX"
           ELSE
               DISPLAY "1F0A NOT HEX"
           END-IF
           IF W-NOTHEX IS PB7482-HEX
               DISPLAY "1G0A HEX"
           ELSE
               DISPLAY "1G0A NOT HEX"
           END-IF
           MOVE 1234,5 TO W-EDIT
           DISPLAY W-EDIT
           STOP RUN.
