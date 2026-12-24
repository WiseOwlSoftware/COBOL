      *>--- conformance-case
      *> id: r85-abbreviated-relation-after-a-class-condition
      *> rules: [1985-SR-VI.6.3.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.6.3.3 SR1: "The omission of the subject of the
      *> relation condition, or"
      *> The last condition omits its subject, and the condition before
      *> it is a class condition, not a relation condition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OWN85C57.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       01  B PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       M.
           IF A = 1 OR B IS NUMERIC OR < 2
               DISPLAY "T".
           STOP RUN.
