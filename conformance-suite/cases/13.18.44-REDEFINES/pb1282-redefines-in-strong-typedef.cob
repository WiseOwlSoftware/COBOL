*>--- conformance-case
*> id: pb1282-redefines-in-strong-typedef
*> rules: [SR-13.18.44.3-14, 2014-SR-13.18.44.2-14,
*>    2002-SR-13.16.42.2-14]
*> flag: {kind: syntax, at: {from: 2002}, conflict: "the REDEFINES entry SB and the entry S1, whose TYPE clause makes the group that holds SA strongly typed"}
*> control: redefines_inside_a_weak_typedef
*> source-format: free
*>---
      *> kb/Work PB1282. ISO 13.18.44.3 SR14: "Data-name-2 shall not be of class object, message-tag, or pointer, a
      *> strongly-typed group item, or an item subordinate to a strongly-typed group item." 13.18.58.4 GR3: "All other
      *> data description clauses and subordinate data descriptions are assumed by data defined using the type-name."
      *> So the REDEFINES written inside the STRONG template STRT is assumed by S1, a strongly-typed group item (ISO
      *> 8.5.3.1: described with a TYPE clause that references a STRONG type declaration), and its data-name-2 SA is an item
      *> subordinate to that strongly-typed group item: refused COBOL1697. 13.18.57.3 SR2 forbids a written
      *> subordinate entry under a TYPE entry, so the template is the only place the clause could be written at all;
      *> the earlier golden pb183_redefines_in_strong_typedef_ok answered 13.18.57.3 SR4 (the TYPE entry's own
      *> subject), a different rule, and pinned the acceptance this negative replaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1282N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 STRT IS TYPEDEF STRONG.
          05 SA PIC X(4) VALUE "abcd".
          05 SB REDEFINES SA PIC X(2). *> <<
       01 S1 TYPE STRT. *> <<
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "SA=" SA IN S1 " SB=" SB IN S1.
           STOP RUN.
