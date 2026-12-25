*>--- conformance-case
*> id: pb1020-inherits-repeated-class
*> rules: [2014-SR-11.3.2-7, 2002-SR-11.2.2-8, SR-11.3.3-7]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb1020-inherits-repeated-class-control
*> requires: [A.4.10]
*> source-format: free
*>---
      *> kb/Work PB1020 - ISO/IEC 1989:2023 section 11.3.3 SR7: "A given class name shall not appear more than once in an
      *> INHERITS clause."  The repeated name breaks this syntax rule; it is not a use of multiple inheritance (one class
      *> is named), so the diagnostic is the rule's, asked before any multiple-inheritance check (kb/Work PB5580).
      *>   cite.py: OK  11.3.3 7)
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1020B INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS PB1020B.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1020C INHERITS FROM PB1020B PB1020B. *> <<
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1020B.
       END CLASS PB1020C.
