      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb6761-alphabet-name-as-condition
      *> rules: [1985-SR-VI.6.3.1.2-p3]
      *> portable: unverified
      *>---
      *> kb/Work PB6761. §1985:VI.6.3.1.2: the class condition is written
      *> identifier IS [NOT] class-name, so at COBOL-85 an alphabet-name is no
      *> class-name and forms no class condition. The bare alphabet-name AL1 is
      *> no condition at any edition (COBOL2318). The test: the diagnostic at
      *> --std 85 does not claim that an alphabet-name forms a class condition,
      *> which EditionCitationNetDriftTests asks of this id.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6761AL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL1 IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF AL1
               DISPLAY "X"
           END-IF.
           STOP RUN.
