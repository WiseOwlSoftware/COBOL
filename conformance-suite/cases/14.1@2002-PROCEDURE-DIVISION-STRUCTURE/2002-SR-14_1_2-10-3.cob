      *>--- conformance-case
      *> id: 2002-SR-14_1_2-10-3
      *> rules: [2002-SR-14.1.2-10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.1.2 SR10: "Formats 1 and 2 may be specified in a
      *> source element if and only if that source element is a
      *> function definition, a function prototype definition, a
      *> method definition, a program definition, or a program
      *> prototype definition." A refusal: the procedure division of
      *> the factory definition below is of format 2, a paragraph
      *> with a statement, and a factory definition is none of these
      *> source elements. A compiler that accepts it fails.
       IDENTIFICATION DIVISION.
       CLASS-ID. PDFACTC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "FACTORY".
       END FACTORY.
       END CLASS PDFACTC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PDFACTM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "MAIN"
           STOP RUN.
       END PROGRAM PDFACTM.
