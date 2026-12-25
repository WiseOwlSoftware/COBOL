      *>--- conformance-case
      *> id: suite14-dynamic-length-structure-undeclared
      *> rules: [SR-13.18.19.3-2, 2014-SR-13.18.19.2-2, GR-8.3.2.2.8-p1,
      *>    2014-GR-8.3.1.1.1.8-p1]
      *> flag: {kind: syntax, at: {from: 2014}, why: "SR2 of the clause makes the missing declaration of the name a syntax violation"}
      *> control: suite14_dynamic_length_structure_declared
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2014:13.18.19.2 SR2: "it shall correspond to a
      *> dynamic-length-structure-name specified in the DYNAMIC LENGTH
      *> STRUCTURE clause in the SPECIAL-NAMES paragraph"
      *> The SPECIAL-NAMES paragraph declares DLS1 and the DYNAMIC
      *> LENGTH clause names DLS2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WC2KXSM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DYNAMIC LENGTH STRUCTURE DLS1 IS PREFIXED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 D PIC X DYNAMIC LENGTH DLS2.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO D
           DISPLAY D "."
           STOP RUN.
