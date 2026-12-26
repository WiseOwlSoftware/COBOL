      *>--- conformance-case
      *> id: replace-comparison-restarts-after-a-partial-match-85
      *> rules: [1985-GR-XII.3.4-6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XII.3.4 GR6d: "When all occurrences of pseudo-text-1 have
      *> been compared and no match has occurred, the next successive
      *> source program text word is then considered as the leftmost
      *> source program text word, and the comparison cycle starts again
      *> with the first occurrence of pseudo-text-1."
      *> Line 1: from the first TAG-S the operand of two words fails at
      *> its second word. The next word is the second TAG-S, and from
      *> there the operand matches: os, then ST.
      *> Line 2: from the first TAG-A the operand of three words fails
      *> at its third word; from the second TAG-A it matches: oa, then
      *> AAB.
      *> Fails if the comparison goes on behind the words that a failed
      *> operand had matched: ososot and oaoaoaob, nothing replaced.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPLREST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TAG-A PIC X(2) VALUE "oa".
       01  TAG-B PIC X(2) VALUE "ob".
       01  TAG-S PIC X(2) VALUE "os".
       01  TAG-T PIC X(2) VALUE "ot".
       PROCEDURE DIVISION.
           REPLACE ==TAG-S TAG-T== BY =="ST"==
                   ==TAG-A TAG-A TAG-B== BY =="AAB"==.
       M-P.
           DISPLAY TAG-S TAG-S TAG-T.
           DISPLAY TAG-A TAG-A TAG-A TAG-B.
           STOP RUN.
