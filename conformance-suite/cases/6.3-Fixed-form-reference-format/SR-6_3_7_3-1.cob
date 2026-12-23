      *>--- conformance-case
      *> id: SR-6_3_7_3-1
      *> rules: [SR-6.3.7.3-p1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: SR-6_3_7_3-1-control
      *> source-format: fixed
      *>---
      *> §2023:6.3.7.3 p1 "An inline comment may be written on any line of
      *> a compilation group except on a line that contains a floating
      *> literal continuation indicator." The marked line has both.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR63731.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       PROCEDURE DIVISION.
<<         MOVE "AB"- *> comment
               "CD" TO W.
           DISPLAY W.
           STOP RUN.
