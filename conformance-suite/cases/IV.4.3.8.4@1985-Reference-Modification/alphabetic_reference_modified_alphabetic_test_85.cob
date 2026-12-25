      *>--- conformance-case
      *> id: alphabetic_reference_modified_alphabetic_test_85
      *> rules: [1985-GR-IV.4.3.8.4.4-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> Control of pb5881-refmod-alphabetic-numeric-test-85: the
      *> ALPHABETIC test may be used with an alphabetic item
      *> (§1985:VI.6.3.1.2), and AB (1:2) has the class of AB
      *> (§1985:IV.4.3.8.4.4 (5)).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5881RAC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  AB PIC A(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
       P0.
           IF AB (1:2) ALPHABETIC DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
