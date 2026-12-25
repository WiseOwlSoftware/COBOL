      *>--- conformance-case
      *> id: set_index_beyond_every_range
      *> rules: [GR-14.9.39.4-2, GR-14.9.39.4-4, 2014-GR-14.9.35.3-4,
      *>    2014-GR-14.6.12.1.5-T14.84, GR-14.6.13.1.6-T13.109]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.4 GR2 a) 1 b and GR4 a) (§2014:14.9.35.3 GR2,
      *> GR4): where the occurrence number is outside the limit of
      *> §2023:13.18.38.4 GR2, "the EC-RANGE-INDEX exception condition is
      *> set to exist", "the execution of the SET statement is
      *> unsuccessful" and "the content of the receiving operand is
      *> unchanged". The implementor sets the limit; an occurrence number
      *> of 31 digits is beyond what an index holds. IX refers to
      *> occurrence 3 before each statement; the declarative shows the
      *> condition and resumes, and IX still refers to occurrence 3.
      *> Fails if the condition is missing or the index has changed.
       >>TURN EC-RANGE-INDEX CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETIXFAR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T VALUE "ABCDE".
          05 E PIC X OCCURS 5 TIMES INDEXED BY IX.
       01 N PIC 9(31) VALUE 9999999999999999999999999999999.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE-INDEX.
       D-P.
           DISPLAY FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           SET IX TO 3
           SET IX TO N - 1
           DISPLAY "TO EXPRESSION " E (IX)
           SET IX TO N
           DISPLAY "TO ITEM " E (IX)
           SET IX UP BY N
           DISPLAY "UP " E (IX)
           SET IX DOWN BY N
           DISPLAY "DOWN " E (IX)
           STOP RUN.
