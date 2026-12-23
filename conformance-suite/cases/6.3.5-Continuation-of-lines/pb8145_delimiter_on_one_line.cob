      *>--- conformance-case
      *> id: pb8145_delimiter_on_one_line
      *> rules: [SR-6.3.5-2,
      *>     2002-SR-6.2.4-p7,
      *>     SR-8.3.5-5,
      *>     2002-SR-8.3.2-5,
      *>     2014-SR-8.3.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:6.3.5 SR2 (§2002:6.2.4; §2014:6.3.4): "All characters
      *> composing any multiple-character separator or
      *> multiple-character indicator shall be specified on the same
      *> line." The control of the pb8145 refusals. Each opening
      *> delimiter stands whole on its continuation line, after a line
      *> that ends in a space: a continuation line that follows
      *> complete words is legal. A continued tag of a COPY or REPLACE
      *> operand, :A: then :B:, puts two colons side by side at the
      *> join; no space stands beside them, so they are two separators,
      *> not the invocation operator, which is "immediately preceded
      *> and followed by a separator space" (§2023:8.7.4). It displays
      *> AB, 1010 and TAGS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8145C.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           REPLACE ==:A:
      -    :B:== BY =="TAGS"==.
           DISPLAY N"AB".
           DISPLAY
            BX"A".
           DISPLAY :A::B:.
           REPLACE OFF.
           STOP RUN.
