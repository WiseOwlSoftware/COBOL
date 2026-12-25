      *>--- conformance-case
      *> id: suite23_push_all_and_pop_all_between_two_clauses
      *> rules: [SR-7.3.20.3-3, SR-7.3.22.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.22.3 SR3 and §2023:7.3.20.3 SR3: the two directives
      *> with ALL stand "between clauses in divisions other than the
      *> procedure division": each between the PICTURE and the VALUE
      *> clause of an entry.
      *> The control of the two tests with one of them inside a clause.
      *> Fails if a directive is refused there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PPCLAUSE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC X(3)
       >>PUSH ALL
           VALUE "ONE".
       01 W-B PIC X(3)
       >>POP ALL
           VALUE "TWO".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY W-A W-B
           STOP RUN.
