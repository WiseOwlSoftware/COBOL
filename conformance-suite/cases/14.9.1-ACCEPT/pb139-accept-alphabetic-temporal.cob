      *>--- conformance-case
      *> id: pb139-accept-alphabetic-temporal
      *> rules: [SR-14.9.1.3-3, 2014-SR-14.9.1.2-3, 2002-SR-14.8.1.2-3,
      *>    GR-8.5.2.1-T2.1, 2014-GR-8.5.2-T3.1, 2002-GR-8.5.2-T3.1,
      *>    GR-14.9.1.4-6]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The PICTURE
      *>    clause and the statement are in the source text"}
      *> control: accept_date_to_an_alphanumeric_item
      *> source-format: fixed
      *>---
      *> §2023:14.9.1.3 SR3 (§2014:14.9.1.2, §2002:14.8.1.2):
      *> "Identifier-2 shall not reference a data item of class
      *> alphabetic". The class and category tables (§2023:8.5.2.1
      *> Table 2, §2014:8.5.2 Table 3, §2002:8.5.2 Table 3) give an
      *> item of category alphabetic the class alphabetic.
      *> A of the marked statement is alphabetic by its PICTURE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACDT1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC A(6).
       PROCEDURE DIVISION.
       MAIN-P.
<<         ACCEPT A FROM DATE
           IF A = SPACES
               DISPLAY "NO DATE"
           ELSE
               DISPLAY "DATE"
           END-IF
           STOP RUN.
