      *>--- conformance-case
      *> id: 2002-SR-6_2-p1
      *> rules: [2002-SR-6.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:6.2 p1: "The format of a fixed-form reference format
      *> line is depicted in Figure 1 — Fixed-form reference format."
      *> Each line of the program has a sequence number in columns 1 to
      *> 6, the indicator in column 7, and its text from column 8 or
      *> 12. The line with an asterisk in column 7 holds a DISPLAY
      *> statement that is comment text. A compiler that reads the
      *> sequence number area as text, or that does not take column 7
      *> as the indicator, refuses the program or prints COMMENT.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. REFFMT.
000300 PROCEDURE DIVISION.
000400*    DISPLAY "COMMENT"
000500     DISPLAY "OK"
000600     DISPLAY "DONE"
000700     STOP RUN.
