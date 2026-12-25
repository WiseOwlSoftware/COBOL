*>--- conformance-case
*> id: pb5978-two-types-cites-2014
*> rules: [SR-8.3.2.2-1, 2014-SR-8.3.1.1.1-p3]
*> source-format: free
*> flag: {kind: syntax, at: [2014]}
*> control: pb5978-two-types-cites-2014-control
*>---
      *> kb/Work PB5978. A refusal at 2014. §2014:8.3.1.1.1: "Within a source element, a given user-defined
      *> word may be used as only one type of user-defined word with the following exceptions", and a
      *> condition-name is in none of them. X is a data-name and a condition-name, so the program is refused
      *> (COBOL2692), and at 2014 the message cites the 2014 clause, not §2023:8.3.2.2 as it did before.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5978T4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9.
       01 Y PIC 9.
          88 X VALUE 1.  *> <<
       PROCEDURE DIVISION.
           DISPLAY "NOT REFUSED"
           STOP RUN.
