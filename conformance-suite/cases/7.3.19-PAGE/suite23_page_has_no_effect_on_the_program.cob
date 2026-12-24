      *>--- conformance-case
      *> id: suite23_page_has_no_effect_on_the_program
      *> rules: [FMT-7.3.19.2, SR-7.3.19.3-1, SR-7.3.19.3-2,
      *>    GR-7.3.19.4-1, GR-7.3.19.4-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.19.2: PAGE [ comment-text-1 ]. §2023:7.3.19.3 SR1:
      *> the text "may contain any character in the compile-time
      *> computer's coded character set except for control characters";
      *> SR2: "Comment-text-1 is not checked syntactically."
      *> §2023:7.3.19.4 GR1: "Comment-text-1 shall serve only as
      *> documentation." GR3: "If a source listing is not being
      *> produced, a PAGE directive shall have no effect."
      *> The comment-texts hold a statement, a COPY of a text that no
      *> library has, a quotation mark that nothing closes, a
      *> pseudo-text delimiter, a directive and characters of no COBOL
      *> word. One directive stands between the operands of a
      *> statement.
      *> Fails if the text is read as source text or checked (WRONG is
      *> shown or the program is refused), or if the directive ends the
      *> statement it stands in.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23PAGE.
       PROCEDURE DIVISION.
       MAIN-P.
       >>PAGE
           DISPLAY "ONE"
       >>PAGE DISPLAY "WRONG" $ % & ' ( ) ; : ? ! # @ + - / = . ~ { }
           DISPLAY "TWO"
       >> PAGE COPY S23-NO-SUCH-TEXT. "NOT CLOSED == >>IF 1 = 2
           DISPLAY "THREE"
       >>PAGE DISPLAY "WRONG"
               " FOUR"
           STOP RUN.
