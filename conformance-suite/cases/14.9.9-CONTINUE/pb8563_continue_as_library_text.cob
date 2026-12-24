      *>--- conformance-case
      *> id: pb8563_continue_as_library_text
      *> rules: [GR-14.9.9.1-p1]
      *> accept: {from: 2023}
      *> files: [PB8563C.cpy]
      *> source-format: fixed
      *>---
      *> §2023:14.9.9.1: "The CONTINUE statement is a no-operation
      *> statement." A library text that holds that one statement is
      *> incorporated by COPY where a statement may stand: between two
      *> statements, as a branch of IF, as the body of an inline PERFORM
      *> and as the whole of a paragraph.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8563M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC X VALUE "1".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "BEFORE"
           COPY PB8563C.
           DISPLAY "AFTER"
           IF N = "1"
               COPY PB8563C.
           ELSE
               DISPLAY "WRONG BRANCH"
           END-IF
           PERFORM 3 TIMES
               COPY PB8563C.
           END-PERFORM
           PERFORM P2
           DISPLAY "END " N
           STOP RUN.
       P2.
           COPY PB8563C.
           .
