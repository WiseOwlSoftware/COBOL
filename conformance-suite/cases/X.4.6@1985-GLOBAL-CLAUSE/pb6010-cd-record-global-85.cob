      *>--- conformance-case
      *> id: pb6010-cd-record-global-85
      *> rules: [1985-SR-X.4.6.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: pb6010-cd-record-global-85-control
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:X.4.6.3 SR1: "The GLOBAL clause may be specified only
      *> in data description entries whose level-number is 01 in the
      *> File Section or the Working-Storage Section, file description
      *> entries, or report description entries." CDIN-REC is a level
      *> 01 entry of the Communication Section (kb/Work PB6010). Fails
      *> if GLOBAL is refused in the Linkage Section alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6010CDF.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDIN FOR INPUT
           SYMBOLIC QUEUE IS IN-QUEUE
           MESSAGE COUNT IS IN-COUNT.
<<     01  CDIN-REC GLOBAL PIC X(87).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "X".
           STOP RUN.
