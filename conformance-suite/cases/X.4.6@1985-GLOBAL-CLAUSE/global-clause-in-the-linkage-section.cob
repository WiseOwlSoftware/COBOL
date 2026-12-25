      *>--- conformance-case
      *> id: global-clause-in-the-linkage-section
      *> rules: [1985-SR-X.4.6.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: linkage_record_without_global
      *> source-format: fixed
      *>---
      *> The GLOBAL clause stands in the linkage section, which the
      *> 1985 rule does not list.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5N014.
       DATA DIVISION.
       LINKAGE SECTION.
<<     01 L PIC X GLOBAL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
