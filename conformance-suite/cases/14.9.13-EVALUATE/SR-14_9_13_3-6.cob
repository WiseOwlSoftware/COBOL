      *>--- conformance-case
      *> id: SR-14_9_13_3-6
      *> rules: [SR-14.9.13.3-6, 2014-SR-14.9.12.2-6,
      *>    2002-SR-14.8.12.2-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.13.3 SR6 (§2014:14.9.12.2 SR6, §2002:14.8.12.2
      *> SR6): how a boolean expression of one boolean character is classified. B1 is 1 and
      *> B0 is 0.
      *> A: with the subject TRUE the object is a condition (a), so 0
      *> does not match and 1 does.
      *> B: with the objects TRUE and FALSE the subject is a condition
      *> (b): it is 0, false.
      *> C: with an identifier as the subject the object is a boolean
      *> expression (c): 0 equals B0.
      *> D: with the subject FALSE the object is a condition (a), so 1
      *> does not match and 0 does.
      *> E and F: one subject, a boolean expression whose value is 1, is
      *> classified for each WHEN phrase. In E it is a condition for
      *> FALSE (b), which does not match, and a boolean expression for
      *> B0 and B"1" (d), of which the second matches. In F it is a
      *> boolean expression for B"0" (d), no match, and a condition for
      *> TRUE (b), a match.
      *> Fails if a pair is refused or if it is compared by another
      *> classification.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1 VALUE B"1".
       01 B0 PIC 1 VALUE B"0".
       PROCEDURE DIVISION.
           EVALUATE TRUE
             WHEN B1 B-AND B0
               DISPLAY "A-WRONG"
             WHEN B1 B-OR B0
               DISPLAY "A-OK"
             WHEN OTHER
               DISPLAY "A-NONE"
           END-EVALUATE
           EVALUATE B1 B-AND B0
             WHEN TRUE
               DISPLAY "B-WRONG"
             WHEN FALSE
               DISPLAY "B-OK"
           END-EVALUATE
           EVALUATE B0
             WHEN B1 B-AND B0
               DISPLAY "C-OK"
             WHEN OTHER
               DISPLAY "C-WRONG"
           END-EVALUATE
           EVALUATE FALSE
             WHEN B1 B-OR B0
               DISPLAY "D-WRONG"
             WHEN B1 B-AND B0
               DISPLAY "D-OK"
             WHEN OTHER
               DISPLAY "D-NONE"
           END-EVALUATE
           EVALUATE B1 B-OR B0
             WHEN FALSE
               DISPLAY "E-WRONG"
             WHEN B0
               DISPLAY "E-ZERO"
             WHEN B"1"
               DISPLAY "E-OK"
             WHEN OTHER
               DISPLAY "E-NONE"
           END-EVALUATE
           EVALUATE B1 B-OR B0
             WHEN B"0"
               DISPLAY "F-WRONG"
             WHEN TRUE
               DISPLAY "F-OK"
             WHEN OTHER
               DISPLAY "F-NONE"
           END-EVALUATE
           STOP RUN.
