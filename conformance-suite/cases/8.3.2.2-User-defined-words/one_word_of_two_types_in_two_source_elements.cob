      *>--- conformance-case
      *> id: one_word_of_two_types_in_two_source_elements
      *> rules: [SR-8.3.2.2-p3, 2014-SR-8.3.1.1.1-p3,
      *>    2002-SR-8.3.1.1.1-p3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.3.2.2, §2014:8.3.1.1.1 and §2002:8.3.1.1.1: "Within a
      *> source element, a given user-defined word may be used as only
      *> one type of user-defined word". ALPHA is a data-name in TYPOUT
      *> and a paragraph-name in the program that it contains; BETA is
      *> a data-name in TYPOUT and a condition-name in TYPSEP, a
      *> separate program.
      *> Fails if the types of the words are collected over the whole
      *> compilation group, or if a contained program takes over those
      *> of its container.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPOUT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ALPHA PIC X VALUE "A".
       01 BETA PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY ALPHA BETA
           CALL "TYPINN"
           CALL "TYPSEP"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPINN.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM ALPHA
           GOBACK.
       ALPHA.
           DISPLAY "CONTAINED".
       END PROGRAM TYPINN.
       END PROGRAM TYPOUT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPSEP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C PIC X VALUE "C".
           88 BETA VALUE "C".
       PROCEDURE DIVISION.
       MAIN-P.
           IF BETA DISPLAY "SEPARATE" END-IF
           GOBACK.
       END PROGRAM TYPSEP.
