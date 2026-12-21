      *>--- conformance-case
      *> id: pb7482-special-names-sequence-2002
      *> rules: [2002-FMT-12.2.6.1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB7482. §2002:5.1: "The words, phrases, clauses,
      *> punctuation, and operands in each general format shall be
      *> written in the compilation group in the sequence given in the
      *> general format, unless otherwise specified by the rules of that
      *> format" (cite.py: OK), and no syntax rule of §2002:12.2.6.2
      *> frees the order of the SPECIAL-NAMES paragraph. §2002:12.2.6.1
      *> prints the symbolic-characters-clause, then CLASS, then
      *> DECIMAL-POINT: this paragraph keeps that sequence, so it is
      *> accepted at 2002. §2014:12.3.6.1 and §2023:12.3.7.2 print the
      *> symbolic-characters-clause AFTER CLASS and DECIMAL-POINT, so the
      *> same paragraph is refused there (COBOL2987,
      *> wiseowl/diagnostics). The run shows both clauses took effect:
      *> "1F0A" is in the class and "1G0A" is not (§2002:12.2.6.3 GR12),
      *> and with DECIMAL-POINT IS COMMA the literal 1234,5 moved to
      *> PIC 9.999,99 edits as 1.234,50 (§2002:12.2.6.3 GR14). A
      *> compiler that refuses the paragraph, or ignores either clause,
      *> fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7482B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS PB7482-SYM IS 66
           CLASS PB7482-HEX IS "0" THRU "9" "A" THRU "F"
           DECIMAL-POINT IS COMMA.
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
