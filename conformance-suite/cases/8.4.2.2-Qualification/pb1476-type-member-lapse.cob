*>--- conformance-case
*> id: pb1476-type-member-lapse
*> rules: [SR-8.4.2.2.1-4, SR-8.4.2.1-p1, 2014-SR-8.4.1.1-4,
*>    2014-SR-8.4.1.1-p1, SR-8.4.2.2.1-p1, 2002-SR-8.4.1.1-4]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb1476-type-member-lapse-control
*> source-format: free
*>---
      *> ISO 8.4.2.2.1: qualification is required unless '4) Any other
      *>   definition of the name is subordinate to a type declaration entry
      *>   for which the type-name is not referenced in any TYPE clause in the
      *>   source unit'. T1 is referenced by the TYPE clause of R inside T2 -
      *>   a TYPE clause in the source unit although T2 itself is unreferenced
      *>   - so X in T1 lapses the exemption and unqualified X is ambiguous
      *>   (kb/Work PB1476). §2014:8.4.1.1 rule 4 is the same
      *>   rule; §2002:8.4.1.1 rule 4 exempts a name below a type
      *>   declaration "not referenced in a TYPE clause". The control has R without the TYPE clause.
      *> Fails if a compiler never counts the names below a type
      *>   declaration, or takes the first or the last definition of X.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1476NLP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 TYPEDEF.
          05 X PIC X.
       01 T2 TYPEDEF.
          05 R TYPE T1.
       01 G.
          05 X PIC X VALUE "G".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY X *> <<
           STOP RUN.
