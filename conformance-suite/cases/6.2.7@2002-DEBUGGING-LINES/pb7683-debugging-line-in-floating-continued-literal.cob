      *>--- conformance-case
      *> id: pb7683-debugging-line-in-floating-continued-literal
      *> rules: [2002-GR-6.2.7-p3, 2002-SR-6.1.2.1-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7683 - a fixed debugging line between the parts of a
      *> literal continued by the floating indicator, without WITH
      *> DEBUGGING MODE. §2002:6.2.7 p3: "After all COPY and REPLACE
      *> statements have been processed, a debugging line has the
      *> characteristics of a comment line if the WITH DEBUGGING MODE
      *> clause is not specified in the SOURCE-COMPUTER paragraph". The
      *> parts of a literal are joined earlier: §2002:6.4 p1, the
      *> logical conversion comes "before the application of replacing
      *> and conditional compilation actions". There the debugging line
      *> is no comment line, so it, not the line after it, is "the next
      *> line that is not a comment line or a blank line" (§2002:6.2.4
      *> p5), and §2002:6.4 GR5 makes it a logical line of its own. The
      *> literal has no continuation line; one error, at the line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7683A.
       PROCEDURE DIVISION.
           DISPLAY "ABC"-
      D    "XYZ"
           "DEF"
           STOP RUN.
