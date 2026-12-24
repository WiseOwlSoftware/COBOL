      *>--- conformance-case
      *> id: comment_text_of_page_is_documentation
      *> rules: [2002-GR-7.2.16.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:7.2.16.3 GR1: "Comment-text-1 shall serve only as
      *> documentation". Each text here would do something if it
      *> were read: a statement that ends the run, a DEFINE
      *> directive, an opening quotation mark, a period in the
      *> middle of a statement, and the words of a REPLACE.
      *> The IF statement that the directives stand in is one
      *> statement: the ELSE phrase is not taken. The variable of
      *> the second text is not defined. FIRST, SECOND, NOT
      *> DEFINED, LAST.
      *> Fails if a comment-text takes part in the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PAGETXT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "FIRST"
           >>PAGE STOP RUN.
           IF A = 1
           >>PAGE . END-IF. ELSE
               DISPLAY "SECOND"
           >>PAGE "NO SECOND QUOTATION MARK
           ELSE
               DISPLAY "WRONG: ELSE"
           END-IF
           >>PAGE >>DEFINE FROMTEXT AS 1
           >>IF FROMTEXT IS DEFINED
           DISPLAY "WRONG: DEFINED"
           >>ELSE
           DISPLAY "NOT DEFINED"
           >>END-IF
           >>PAGE REPLACE ==LAST== BY ==WRONG==.
           DISPLAY "LAST"
           STOP RUN.
