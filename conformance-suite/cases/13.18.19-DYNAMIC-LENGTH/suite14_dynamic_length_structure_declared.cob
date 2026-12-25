      *>--- conformance-case
      *> id: suite14_dynamic_length_structure_declared
      *> rules: [SR-13.18.19.3-2, 2014-SR-13.18.19.2-2, FMT-13.16.2,
      *>    2014-FMT-13.16.1]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2014:13.18.19.2 SR2: "it shall correspond to a
      *> dynamic-length-structure-name specified in the DYNAMIC LENGTH
      *> STRUCTURE clause in the SPECIAL-NAMES paragraph"
      *> The structure-name of the DYNAMIC LENGTH clause is the one that
      *> the SPECIAL-NAMES paragraph declares.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WKIZ47O.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DYNAMIC LENGTH STRUCTURE DLS1 IS PREFIXED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC X DYNAMIC LENGTH DLS1.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO D
           DISPLAY D "."
           STOP RUN.
