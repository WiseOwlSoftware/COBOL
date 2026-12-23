      *>--- conformance-case
      *> id: pb8145_colons_of_continued_tags
      *> rules: [SR-6.3.5-2, 2014-SR-6.3.4-p7]
      *> accept: {from: 85}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The control of pb8145-invocation-operator-split. A continued
      *> operand of a REPLACE statement, the tags :A: then :B:, puts
      *> two colons side by side at the join. No space stands beside
      *> them, so they are two separators, each on one line, and not
      *> the invocation operator, which is "immediately preceded and
      *> followed by a separator space" (§2023:8.7.4). COBOL-85 has no
      *> such operator. It displays TAGS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8145C.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           REPLACE ==:A:
      -    :B:== BY =="TAGS"==.
           DISPLAY :A::B:.
           REPLACE OFF.
           STOP RUN.
