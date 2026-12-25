*>--- conformance-case
*> id: pb1368-constant-from-defined-later
*> rules: [GR-7.3.11.4-1, SR-13.10.3-8, 2014-GR-7.3.9.3-1,
*>    2014-SR-13.10.2-8, 2014-SR-8.4.5.8-p1, SR-8.4.6.9-p1,
*>    2002-SR-8.4.5.8-p1, 2002-SR-13.9.2-8]
*> flag: {kind: syntax, at: {from: 2002}, why: "The directive and the constant entry are in the source text"}
*> control: pb1368-constant-from-defined-later-ok
*> source-format: free
*>---
      *> 7.3.11.4 GR1 scopes a definition to the "text that follows a DEFINE directive", so a DEFINE written after
      *> the constant entry does not reach it; 13.10.3 SR8 then refuses FROM LATER (kb/Work PB1368).
      *> 8.4.6.9: the scope of the name is "from the point of definition to the end of the compilation group".
      *> Fails if the entry takes the value from a table of all the directives of the group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1368LATER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT FROM LATER. *> <<
       >>DEFINE LATER AS 5
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
